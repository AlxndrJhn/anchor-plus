import {
  Injectable,
  Logger,
  BadRequestException,
  UnauthorizedException,
  ConflictException,
  ForbiddenException,
  InternalServerErrorException,
  HttpException,
} from '@nestjs/common';
import { randomBytes } from 'crypto';
import type { UserInfoResponse, TokenEndpointResponse } from 'openid-client';
import { AuthService } from '../auth.service';
import { OidcConfigService } from './oidc-config.service';
import {
  OidcClientService,
  type MobileCodeChecks,
  type ProviderEndpoints,
} from './oidc-client.service';
import { OidcStateService } from './oidc-state.service';
import { OidcUserService } from './oidc-user.service';
import { TwoStepService } from '../two-step.service';
import { PrismaService } from '../../prisma/prisma.service';
import { SyncEventsService } from '../../sync/sync-events.service';
import { UserStatus } from '../../generated/prisma/enums';
import type {
  OidcAuthResult,
  OidcIdentityKey,
  OidcSignIn,
  OidcUserClaims,
  ProviderSession,
  ProviderSignOut,
} from './oidc.types';
import { getErrorMessage } from './oidc.utils';
import { PRIMARY_OIDC_PROVIDER_ID, normalizeIssuer } from './oidc-providers';
import { coded, ErrorCode } from '../../common/errors/coded';

export type { OidcAuthResult } from './oidc.types';

/** The stable code an exception carries, from coded(). */
function codeOf(error: HttpException): ErrorCode | undefined {
  const body = error.getResponse();
  const code =
    typeof body === 'object' && body !== null
      ? (body as { code?: unknown }).code
      : undefined;
  return typeof code === 'string' ? (code as ErrorCode) : undefined;
}

@Injectable()
export class OidcService {
  private readonly logger = new Logger(OidcService.name);

  constructor(
    private readonly authService: AuthService,
    private readonly oidcConfigService: OidcConfigService,
    private readonly oidcClientService: OidcClientService,
    private readonly oidcStateService: OidcStateService,
    private readonly oidcUserService: OidcUserService,
    private readonly twoStepService: TwoStepService,
    private readonly prisma: PrismaService,
    private readonly syncEvents: SyncEventsService,
  ) {}

  /**
   * Get authorization URL to redirect user to OIDC provider
   */
  async getAuthorizationUrl(
    redirectUrl?: string,
    linkUserId?: string,
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
  ): Promise<string> {
    await this.requireProvider(providerId);
    const validatedRedirect = this.validateRedirectUrl(redirectUrl);

    // Generate state for CSRF protection
    const state = this.oidcClientService.generateState();

    // Generate PKCE
    const pkce = await this.oidcClientService.generatePKCE();

    // Store state
    this.oidcStateService.storeState(
      state,
      pkce.codeVerifier,
      validatedRedirect,
      linkUserId,
      providerId,
    );

    // Build authorization URL
    return this.oidcClientService.buildAuthorizationUrl(
      state,
      pkce.codeChallenge,
      providerId,
    );
  }

  /** A provider people can sign in with, or a 400 naming the problem. */
  private async requireProvider(providerId: string) {
    const provider = await this.oidcConfigService.getProvider(providerId);
    if (!provider?.issuerUrl) {
      throw (await this.oidcConfigService.isEnabled())
        ? coded(
            new BadRequestException('Unknown sign-in provider'),
            ErrorCode.OIDC_PROVIDER_NOT_FOUND,
          )
        : coded(
            new BadRequestException('OIDC is not enabled'),
            ErrorCode.OIDC_DISABLED,
          );
    }
    return { ...provider, issuerUrl: provider.issuerUrl };
  }

  /** How accounts are linked to this provider. */
  private identityKey(provider: {
    id: string;
    issuerUrl: string;
  }): OidcIdentityKey {
    return {
      issuer: normalizeIssuer(provider.issuerUrl),
      isPrimary: provider.id === PRIMARY_OIDC_PROVIDER_ID,
    };
  }

  /** The state belongs to a signed-in person connecting their account. */
  isLinkState(state: string): boolean {
    return !!this.oidcStateService.getState(state)?.linkUserId;
  }

  /**
   * Handle OIDC callback - exchange code for tokens and create/link user.
   * Hands out no session: that happens when the one-time code is exchanged,
   * after the authenticator app's code when the account has one.
   */
  async handleCallback(
    callbackUrl: string,
    stateFromProvider: string,
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
  ): Promise<OidcSignIn | { linked: true }> {
    // Retrieve and validate state. It must come back to the callback of the
    // provider it was sent to, so one provider can't answer for another.
    const storedState = this.oidcStateService.getState(stateFromProvider);
    if (!storedState) {
      throw coded(
        new BadRequestException('Invalid or expired state'),
        ErrorCode.OIDC_STATE_INVALID,
      );
    }

    // Clean up state immediately after validation
    this.oidcStateService.deleteState(stateFromProvider);
    if (storedState.providerId !== providerId) {
      throw coded(
        new BadRequestException('Invalid or expired state'),
        ErrorCode.OIDC_STATE_INVALID,
      );
    }

    try {
      const provider = await this.requireProvider(providerId);

      // Parse callback URL
      const callbackUrlObj = new URL(callbackUrl);

      // Exchange code for tokens
      const tokenResponse = await this.oidcClientService.exchangeCodeForTokens(
        callbackUrlObj,
        storedState.state,
        storedState.codeVerifier,
        providerId,
      );

      const claims = await this.claimsFromTokens(tokenResponse, providerId);
      const identity = this.identityKey(provider);

      // A signed-in person connecting their account keeps their session.
      if (storedState.linkUserId) {
        await this.oidcUserService.linkUser(
          storedState.linkUserId,
          claims,
          identity,
        );
        return { linked: true };
      }

      // Find or create user (auto-links by email when match found)
      const user = await this.oidcUserService.findOrCreateUser(
        claims,
        identity,
      );

      this.refusePending(user.status);

      return {
        userId: user.id,
        redirectUrl:
          this.validateRedirectUrl(storedState.redirectUrl, '/') ?? '/',
        provider: this.providerSessionOf(tokenResponse, providerId),
      };
    } catch (error) {
      this.logger.error('OIDC callback error:', error);
      throw this.signInFailure(
        error,
        'Failed to process OIDC callback. Please try again from the login page.',
      );
    }
  }

  /**
   * Create a short-lived one-time code that stands for the provider sign-in.
   * Used to avoid passing the JWT in the redirect URL.
   */
  createExchangeCode(signIn: OidcSignIn): string {
    const code = randomBytes(32).toString('hex');
    this.oidcStateService.storeExchangeResult(code, signIn);
    return code;
  }

  /**
   * Exchange a one-time code for a session. An account with an authenticator
   * app needs its code too ([totp], or a recovery code), answered like the
   * password sign-in answers. The exchange code survives a missing or wrong
   * code until it expires, so the person can try again; the authenticator's
   * own lockout limits the guesses. It is used up once a session is made.
   */
  async exchangeCode(code: string, totp?: string): Promise<OidcAuthResult> {
    const signIn = this.oidcStateService.peekExchangeCode(code);
    if (!signIn) {
      throw this.loginCodeInvalid();
    }
    try {
      await this.twoStepService.checkSignIn(signIn.userId, totp);
    } catch (error) {
      if (!totp?.trim()) this.oidcStateService.holdExchangeCode(code);
      throw error;
    }
    // Two requests may have got this far with the same code; one wins.
    if (!this.oidcStateService.consumeExchangeCode(code)) {
      throw this.loginCodeInvalid();
    }
    return this.issueSession(
      signIn.userId,
      signIn.redirectUrl,
      signIn.provider,
    );
  }

  private loginCodeInvalid() {
    return coded(
      new BadRequestException(
        'Invalid or expired login code. Please sign in again from the login page.',
      ),
      ErrorCode.OIDC_LOGIN_CODE_INVALID,
    );
  }

  /** The tokens for a provider sign-in that passed every check. */
  private async issueSession(
    userId: string,
    redirectUrl: string,
    provider?: ProviderSession,
  ): Promise<OidcAuthResult> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        name: true,
        profileImage: true,
        isAdmin: true,
        status: true,
        createdAt: true,
        updatedAt: true,
      },
    });
    if (!user) {
      throw this.loginCodeInvalid();
    }
    if (user.status === UserStatus.pending) {
      throw coded(
        new UnauthorizedException(
          'Account pending approval. Please wait for an administrator to approve your account.',
        ),
        ErrorCode.ACCOUNT_PENDING,
      );
    }
    const tokens = await this.authService.createTokenPair(
      user.id,
      user.email,
      undefined,
      undefined,
      await this.keptProviderSession(provider),
    );
    return {
      access_token: tokens.access_token,
      refresh_token: tokens.refresh_token,
      user,
      redirectUrl,
    };
  }

  /**
   * Exchange mobile IdP access token for app tokens. An account with an
   * authenticator app needs its code too ([totp]); the phone asks for it and
   * sends the same access token again with it. The phone's [idToken] from the
   * provider, when it sends one and it checks out, is kept with the session
   * for signing out of the provider too.
   */
  async exchangeMobileToken(
    accessToken: string,
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
    totp?: string,
    idToken?: string,
  ): Promise<OidcAuthResult> {
    const provider = await this.requireProvider(providerId);
    const userinfo = await this.oidcClientService.fetchUserInfo(
      accessToken,
      undefined,
      providerId,
    );
    if (!userinfo) {
      throw coded(
        new UnauthorizedException(
          'Invalid or expired OIDC token. Please sign in again.',
        ),
        ErrorCode.OIDC_TOKEN_INVALID,
      );
    }

    const emptyTokenResponse = {
      claims: () => ({}),
    } as unknown as TokenEndpointResponse;
    const claims = this.extractUserClaims(emptyTokenResponse, userinfo);

    const user = await this.oidcUserService.findOrCreateUser(
      claims,
      this.identityKey(provider),
    );

    this.refusePending(user.status);

    await this.twoStepService.checkSignIn(user.id, totp);
    return this.issueSession(
      user.id,
      '/',
      await this.phoneProviderSession(providerId, claims.subject, idToken),
    );
  }

  /**
   * Redeems the authorization code the phone app got from a provider. The
   * phone runs the authorization step and checks the state; the server
   * redeems the code with its own credentials, so providers that require a
   * client secret work and the secret stays here. PKCE binds the code to the
   * phone. An account with an authenticator app gets the two-step answer with
   * a `loginCode`, which the phone exchanges with the code (POST exchange).
   */
  async exchangeMobileCode(
    code: string,
    checks: MobileCodeChecks,
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
  ): Promise<OidcAuthResult> {
    const provider = await this.requireProvider(providerId);
    let userId: string;
    let session: ProviderSession;
    try {
      const tokenResponse = await this.oidcClientService.exchangeMobileCode(
        code,
        checks,
        providerId,
      );
      const claims = await this.claimsFromTokens(tokenResponse, providerId);
      const user = await this.oidcUserService.findOrCreateUser(
        claims,
        this.identityKey(provider),
      );
      this.refusePending(user.status);
      userId = user.id;
      session = this.providerSessionOf(tokenResponse, providerId);
    } catch (error) {
      this.logger.error('OIDC phone code exchange failed:', error);
      throw this.signInFailure(
        error,
        'Failed to complete the provider sign-in.',
      );
    }

    try {
      await this.twoStepService.checkSignIn(userId, undefined);
    } catch (error) {
      // The provider's code is used up, so the second step goes on with a
      // one-time login code, like the web's.
      if (error instanceof UnauthorizedException) {
        const loginCode = this.createExchangeCode({
          userId,
          redirectUrl: '/',
          provider: session,
        });
        this.oidcStateService.holdExchangeCode(loginCode);
        const body = error.getResponse();
        if (typeof body === 'object' && body !== null) {
          Object.assign(body, { loginCode });
        }
      }
      throw error;
    }
    return this.issueSession(userId, '/', session);
  }

  /** A provider's endpoints, for the phone app's authorization step. */
  async providerEndpoints(
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
  ): Promise<ProviderEndpoints> {
    await this.requireProvider(providerId);
    try {
      return await this.oidcClientService.endpoints(providerId);
    } catch (error) {
      throw this.signInFailure(error, 'Could not reach the OIDC provider.');
    }
  }

  /** The person the tokens stand for, checked against the provider. */
  private async claimsFromTokens(
    tokenResponse: TokenEndpointResponse,
    providerId: string,
  ): Promise<OidcUserClaims> {
    // Pass the ID token's subject so userinfo is checked against it.
    const expectedSubject = (
      tokenResponse as { claims?: () => { sub?: string } | undefined }
    ).claims?.()?.sub;
    const userinfo = tokenResponse.access_token
      ? await this.oidcClientService.fetchUserInfo(
          tokenResponse.access_token,
          expectedSubject,
          providerId,
        )
      : null;
    return this.extractUserClaims(tokenResponse, userinfo);
  }

  /** The provider sign-in to keep with the session, to sign out of it too. */
  private providerSessionOf(
    tokenResponse: TokenEndpointResponse,
    providerId: string,
  ): ProviderSession {
    const sid = (
      tokenResponse as { claims?: () => { sid?: unknown } | undefined }
    ).claims?.()?.sid;
    return {
      providerId,
      ...(typeof sid === 'string' && sid ? { sid } : {}),
      ...(tokenResponse.id_token ? { idToken: tokenResponse.id_token } : {}),
    };
  }

  private refusePending(status: string): void {
    if (status === UserStatus.pending) {
      throw coded(
        new UnauthorizedException(
          'Account pending approval. Please wait for an administrator to approve your account.',
        ),
        ErrorCode.ACCOUNT_PENDING,
      );
    }
  }

  /**
   * Anchor+'s own refusals pass through. Anything else is the provider's
   * error, whose text goes along as `detail` so the apps can show it, or a
   * fault of Anchor+'s, which shows only its own message.
   */
  private signInFailure(error: unknown, fallback: string): HttpException {
    if (
      error instanceof BadRequestException ||
      error instanceof UnauthorizedException ||
      error instanceof ConflictException ||
      error instanceof ForbiddenException
    ) {
      return error;
    }
    const msg = getErrorMessage(error, fallback);
    const isProviderError =
      !(error instanceof Error) || !!(error as { cause?: unknown }).cause;
    return isProviderError
      ? coded(
          new InternalServerErrorException(`OIDC provider error: ${msg}`),
          ErrorCode.OIDC_PROVIDER_ERROR,
          { detail: msg },
        )
      : coded(
          new InternalServerErrorException(msg),
          error instanceof HttpException
            ? (codeOf(error) ?? ErrorCode.OIDC_SIGN_IN_FAILED)
            : ErrorCode.OIDC_SIGN_IN_FAILED,
        );
  }

  /**
   * What the session keeps of its provider sign-in: always which provider,
   * and its ID token (which holds the person's name and email) only while
   * that provider signs out together with Anchor+, the one thing it's for.
   */
  private async keptProviderSession(
    provider?: ProviderSession,
  ): Promise<ProviderSession | undefined> {
    if (!provider?.idToken) return provider;
    const config = await this.oidcConfigService.getProvider(
      provider.providerId,
    );
    if (config?.syncSignOut) return provider;
    const { idToken: _dropped, ...rest } = provider;
    return rest;
  }

  /**
   * The provider sign-in behind a phone's session. Its ID token counts only
   * when the provider signed it for this person; otherwise the session is
   * still known to come from the provider, for a sign-out there that names
   * the person.
   */
  private async phoneProviderSession(
    providerId: string,
    subject: string,
    idToken?: string,
  ): Promise<ProviderSession> {
    if (!idToken) return { providerId };
    const config = await this.oidcConfigService.getProvider(providerId);
    if (!config?.syncSignOut) return { providerId };
    try {
      const { sub, sid } = await this.oidcClientService.verifyIdToken(
        providerId,
        idToken,
      );
      if (sub !== subject) throw new Error('it is about someone else');
      return { providerId, idToken, ...(sid ? { sid } : {}) };
    } catch (error) {
      this.logger.warn(
        `Ignoring the phone's ID token from ${providerId}: ${getErrorMessage(error, 'it did not check out')}`,
      );
      return { providerId };
    }
  }

  /**
   * How an app signs out of the provider after signing out of Anchor+, for a
   * session that began with a provider that has signing out together on.
   * Undefined otherwise, or when the provider has no sign-out page.
   */
  async providerSignOut(
    provider?: ProviderSession,
  ): Promise<ProviderSignOut | undefined> {
    if (!provider?.idToken) return undefined;
    try {
      const config = await this.oidcConfigService.getProvider(
        provider.providerId,
      );
      if (!config?.syncSignOut) return undefined;
      return await this.oidcClientService.signOutOf(
        provider.providerId,
        provider.idToken,
      );
    } catch (error) {
      this.logger.warn('Could not prepare the provider sign-out:', error);
      return undefined;
    }
  }

  /**
   * A provider's back-channel logout: ends the Anchor+ sessions of the
   * provider sign-in its token names, and closes those people's event
   * streams so their apps notice at once.
   */
  async handleBackChannelLogout(
    providerId: string,
    logoutToken: string,
  ): Promise<void> {
    const provider = await this.oidcConfigService.getProvider(providerId);
    if (!provider?.issuerUrl) {
      throw coded(
        new BadRequestException('Unknown sign-in provider'),
        ErrorCode.OIDC_PROVIDER_NOT_FOUND,
      );
    }
    if (!provider.syncSignOut) {
      throw coded(
        new BadRequestException(
          'Signing out together with this provider is turned off',
        ),
        ErrorCode.OIDC_SIGN_OUT_SYNC_OFF,
      );
    }
    const { sub, sid } = await this.oidcClientService.verifyLogoutToken(
      providerId,
      logoutToken,
    );
    const userId = sub
      ? await this.oidcUserService.findUserIdBySubject(
          sub,
          this.identityKey({ id: provider.id, issuerUrl: provider.issuerUrl }),
        )
      : undefined;
    if (!userId && !sid) return;

    const ended = await this.authService.endProviderSessions({
      providerId,
      sid,
      userId,
    });
    for (const id of ended) this.syncEvents.disconnect(id);
    if (ended.length > 0) {
      this.logger.log(
        `A sign-out at ${providerId} ended the sessions of ${ended.length} account(s)`,
      );
    }
  }

  /**
   * Extract user claims from OIDC token response and userinfo.
   */
  private extractUserClaims(
    tokenResponse: TokenEndpointResponse,
    userinfo: UserInfoResponse | null,
  ): OidcUserClaims {
    const idTokenClaims =
      (
        tokenResponse as { claims?: () => Record<string, unknown> }
      ).claims?.() ?? {};

    const email = (userinfo?.email ?? idTokenClaims.email) as string;
    const name = (userinfo?.name?.trim() ??
      idTokenClaims.name ??
      userinfo?.preferred_username ??
      email?.split('@')[0]) as string;
    const subject = (userinfo?.sub ?? idTokenClaims.sub) as string;
    const picture = (userinfo?.picture ?? idTokenClaims.picture) as
      string | undefined;
    // Some providers send it as the string "true".
    const verified = userinfo?.email_verified ?? idTokenClaims.email_verified;
    const emailVerified = verified === true || verified === 'true';

    if (!email || !subject) {
      throw coded(
        new BadRequestException(
          'OIDC provider did not return required claims (email, sub)',
        ),
        ErrorCode.OIDC_CLAIMS_MISSING,
      );
    }

    if (!this.isValidEmail(email)) {
      throw coded(
        new BadRequestException(
          'OIDC provider returned an invalid email claim',
        ),
        ErrorCode.OIDC_EMAIL_INVALID,
      );
    }

    return { email, name, subject, picture, emailVerified };
  }

  /**
   * Resolves a redirect against the app URL and returns its path, search and
   * hash; anything that leaves the app's origin is rejected. Returns undefined
   * for empty. Throws if invalid, unless a fallback is given.
   */
  private validateRedirectUrl(
    redirectUrl: string | undefined,
    fallback?: string,
  ): string | undefined {
    const trimmed = redirectUrl?.trim();
    if (!trimmed) {
      return fallback;
    }
    try {
      const app = new URL(this.oidcConfigService.getAppUrl());
      const redirect = new URL(trimmed, app);
      if (redirect.origin === app.origin) {
        return redirect.pathname + redirect.search + redirect.hash;
      }
    } catch {
      // Not a URL.
    }
    this.logger.warn(`Invalid redirect URL: ${trimmed}`);
    if (fallback !== undefined) return fallback;
    throw coded(
      new BadRequestException('Invalid redirect URL'),
      ErrorCode.OIDC_REDIRECT_INVALID,
    );
  }

  private isValidEmail(value: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return (
      typeof value === 'string' && value.length <= 255 && emailRegex.test(value)
    );
  }
}
