import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Query,
  Req,
  Res,
  Header,
  HttpCode,
  HttpStatus,
  BadRequestException,
  HttpException,
  InternalServerErrorException,
  UseGuards,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import type { User } from 'src/generated/prisma/client';
import { JwtAuthGuard } from '../jwt-auth.guard';
import { CurrentUser } from '../decorators/current-user.decorator';
import { OidcService } from './oidc.service';
import { OidcConfigService } from './oidc-config.service';
import { getErrorMessage } from './oidc.utils';
import { PRIMARY_OIDC_PROVIDER_ID } from './oidc-providers';
import { SIGNED_OUT_STATE } from './oidc.constants';
import { coded, ErrorCode } from '../../common/errors/coded';

/** The provider a request names; the first one when it names none. */
function providerIdOf(value: unknown): string {
  if (value === undefined || value === null || value === '') {
    return PRIMARY_OIDC_PROVIDER_ID;
  }
  if (typeof value !== 'string') {
    throw coded(
      new BadRequestException('Invalid provider'),
      ErrorCode.OIDC_PROVIDER_INVALID,
    );
  }
  return value;
}

/** The authenticator app's code (or a recovery code) sent along, if any. */
function totpOf(value: unknown): string | undefined {
  if (value === undefined || value === null || value === '') return undefined;
  if (typeof value !== 'string' || value.length > 64) {
    throw coded(
      new BadRequestException('Invalid code'),
      ErrorCode.OIDC_CALLBACK_INVALID,
    );
  }
  return value;
}

/** A required text field of a request. */
function requiredTextOf(value: unknown, what: string): string {
  if (typeof value !== 'string' || !value.trim() || value.length > 4096) {
    throw coded(
      new BadRequestException(`Missing or invalid ${what}`),
      ErrorCode.OIDC_CALLBACK_INVALID,
    );
  }
  return value;
}

/** A JWT the phone sends along: a string of sane length, if anything. */
function idTokenOf(value: unknown): string | undefined {
  if (value === undefined || value === null || value === '') return undefined;
  if (typeof value !== 'string' || value.length > 16384) {
    throw coded(
      new BadRequestException('Invalid id_token'),
      ErrorCode.OIDC_CALLBACK_INVALID,
    );
  }
  return value;
}

/** An optional text field; blank counts as left out. */
function optionalTextOf(value: unknown, what: string): string | undefined {
  if (value === undefined || value === null) return undefined;
  if (typeof value !== 'string' || value.length > 4096) {
    throw coded(
      new BadRequestException(`Invalid ${what}`),
      ErrorCode.OIDC_CALLBACK_INVALID,
    );
  }
  return value.trim() || undefined;
}

/** The stable code an exception carries, from coded(). */
function codeOf(error: unknown): string | undefined {
  if (!(error instanceof HttpException)) return undefined;
  const body = error.getResponse();
  const code =
    typeof body === 'object' && body !== null
      ? (body as { code?: unknown }).code
      : undefined;
  return typeof code === 'string' ? code : undefined;
}

@Controller('api/auth/oidc')
export class OidcController {
  constructor(
    private readonly oidcService: OidcService,
    private readonly oidcConfigService: OidcConfigService,
  ) {}

  /**
   * Get OIDC configuration (public endpoint)
   */
  @Get('config')
  async getConfig() {
    return this.oidcConfigService.getPublicConfig();
  }

  /**
   * Initiate OIDC login flow with one provider (?provider=<id>, the first
   * when left out).
   */
  @Get('initiate')
  async initiate(
    @Query('redirect') redirectUrl: string | undefined,
    @Query('provider') provider: unknown,
    @Res() res: Response,
  ) {
    try {
      const isEnabled = await this.oidcConfigService.isEnabled();
      if (!isEnabled) {
        throw coded(
          new BadRequestException('OIDC is not enabled'),
          ErrorCode.OIDC_DISABLED,
        );
      }

      const authUrl = await this.oidcService.getAuthorizationUrl(
        redirectUrl,
        undefined,
        providerIdOf(provider),
      );
      return res.redirect(authUrl);
    } catch (error) {
      if (error instanceof BadRequestException) {
        throw error;
      }
      throw coded(
        new InternalServerErrorException('Failed to initiate OIDC login'),
        ErrorCode.OIDC_SIGN_IN_FAILED,
      );
    }
  }

  /**
   * Start connecting the signed-in person to a provider. Returns the
   * provider's address for the app to open, since a redirect can't carry the
   * session.
   */
  @UseGuards(JwtAuthGuard)
  @Post('link')
  async link(@CurrentUser() user: User, @Body('provider') provider: unknown) {
    const isEnabled = await this.oidcConfigService.isEnabled();
    if (!isEnabled) {
      throw coded(
        new BadRequestException('OIDC is not enabled'),
        ErrorCode.OIDC_DISABLED,
      );
    }
    return {
      url: await this.oidcService.getAuthorizationUrl(
        undefined,
        user.id,
        providerIdOf(provider),
      ),
    };
  }

  /**
   * Handle the first provider's OIDC callback, at the address it had before
   * there could be several.
   */
  @Get('callback')
  callback(
    @Req() req: Request,
    @Query('code') code: string | undefined,
    @Query('state') state: string | undefined,
    @Query('error') error: string | undefined,
    @Query('error_description') errorDescription: string | undefined,
    @Res() res: Response,
  ) {
    return this.finish(
      PRIMARY_OIDC_PROVIDER_ID,
      req,
      res,
      code,
      state,
      error,
      errorDescription,
    );
  }

  /**
   * Handle another provider's OIDC callback.
   */
  @Get('callback/:provider')
  providerCallback(
    @Param('provider') provider: string,
    @Req() req: Request,
    @Query('code') code: string | undefined,
    @Query('state') state: string | undefined,
    @Query('error') error: string | undefined,
    @Query('error_description') errorDescription: string | undefined,
    @Res() res: Response,
  ) {
    return this.finish(
      provider,
      req,
      res,
      code,
      state,
      error,
      errorDescription,
    );
  }

  /**
   * Redirects to the frontend with a one-time exchange code.
   */
  private async finish(
    providerId: string,
    req: Request,
    res: Response,
    code: string | undefined,
    state: string | undefined,
    error: string | undefined,
    errorDescription: string | undefined,
  ) {
    const frontendUrl = this.oidcConfigService.getAppUrl();

    // The provider sends people back here after signing them out there.
    if (!code && !error && (!state || state === SIGNED_OUT_STATE)) {
      return res.redirect(`${frontendUrl}/login`);
    }

    // Connecting a signed-in account goes back to Settings, where it began.
    const isLink = !!state && this.oidcService.isLinkState(state);
    // The code, when there is one, lets the app say it in its own language.
    const failTo = (message: string, status?: number, errorCode?: string) => {
      const codePart = errorCode
        ? `&error_code=${encodeURIComponent(errorCode)}`
        : '';
      return isLink
        ? `${frontendUrl}/settings?provider_error=${encodeURIComponent(message)}${codePart}`
        : `${frontendUrl}/login?error=${encodeURIComponent(message)}${status ? `&status=${status}` : ''}${codePart}`;
    };

    if (error) {
      return res.redirect(failTo(errorDescription || error));
    }

    // Anchor's own errors carry a status; the provider's come without one.
    if (!code || !state) {
      return res.redirect(failTo('Missing authorization code or state', 400));
    }

    try {
      const callbackUrl = `${this.oidcConfigService.getAppUrl()}${req.originalUrl}`;
      const result = await this.oidcService.handleCallback(
        callbackUrl,
        state,
        providerId,
      );
      if ('linked' in result) {
        return res.redirect(`${frontendUrl}/settings?provider=connected`);
      }
      const exchangeCode = this.oidcService.createExchangeCode(result);
      const redirectUrl = result.redirectUrl ?? '/';

      return res.redirect(
        `${frontendUrl}/login?code=${encodeURIComponent(exchangeCode)}&redirect=${encodeURIComponent(redirectUrl)}`,
      );
    } catch (error) {
      const errorMsg = getErrorMessage(
        error,
        'Failed to process OIDC callback',
      );
      const status = error instanceof HttpException ? error.getStatus() : 500;
      return res.redirect(failTo(errorMsg, status, codeOf(error)));
    }
  }

  /**
   * Exchange a one-time code for access token and user
   */
  @Post('exchange')
  exchange(
    @Body('code') code: string | undefined,
    @Body('totp') totp: unknown,
  ) {
    if (!code || typeof code !== 'string') {
      throw coded(
        new BadRequestException('Missing or invalid code'),
        ErrorCode.OIDC_CALLBACK_INVALID,
      );
    }
    return this.oidcService.exchangeCode(code, totpOf(totp));
  }

  /**
   * Exchange a phone's IdP access token, from the provider it names (the
   * first when it names none), for app tokens
   */
  @Post('exchange/mobile')
  async exchangeMobile(
    @Body('access_token') accessToken: string | undefined,
    @Body('provider') provider: unknown,
    @Body('totp') totp: unknown,
    @Body('id_token') idToken: unknown,
  ) {
    if (!accessToken || typeof accessToken !== 'string') {
      throw coded(
        new BadRequestException('Missing or invalid access_token'),
        ErrorCode.OIDC_CALLBACK_INVALID,
      );
    }
    return this.oidcService.exchangeMobileToken(
      accessToken,
      providerIdOf(provider),
      totpOf(totp),
      idTokenOf(idToken),
    );
  }

  /**
   * OpenID Connect Back-Channel Logout for the first provider: it calls this
   * when someone signs out there, and the Anchor+ sessions of that sign-in
   * end too.
   */
  @Post('backchannel-logout')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  async backChannelLogout(@Body('logout_token') logoutToken: unknown) {
    await this.oidcService.handleBackChannelLogout(
      PRIMARY_OIDC_PROVIDER_ID,
      logoutTokenOf(logoutToken),
    );
  }

  /** The same for another provider. */
  @Post('backchannel-logout/:provider')
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'no-store')
  async providerBackChannelLogout(
    @Param('provider') provider: string,
    @Body('logout_token') logoutToken: unknown,
  ) {
    await this.oidcService.handleBackChannelLogout(
      provider,
      logoutTokenOf(logoutToken),
    );
  }

  /**
   * Redeem the authorization code a phone got from the provider it names
   * (the first when it names none), with the PKCE verifier and the nonce
   * AppAuth sent, and the provider's `iss` (RFC 9207) when it sent one. The
   * server's own client credentials redeem it, so the secret stays here.
   */
  @Post('exchange/mobile-code')
  exchangeMobileCode(
    @Body('code') code: unknown,
    @Body('code_verifier') codeVerifier: unknown,
    @Body('nonce') nonce: unknown,
    @Body('iss') iss: unknown,
    @Body('provider') provider: unknown,
  ) {
    return this.oidcService.exchangeMobileCode(
      requiredTextOf(code, 'authorization code'),
      {
        codeVerifier: requiredTextOf(codeVerifier, 'PKCE verifier'),
        nonce: optionalTextOf(nonce, 'nonce'),
        iss: optionalTextOf(iss, 'issuer'),
      },
      providerIdOf(provider),
    );
  }

  /**
   * The authorization and token endpoints of the provider a phone names
   * (?provider=<id>, the first when left out), so the phone needs no
   * discovery of its own.
   */
  @Get('endpoints')
  endpoints(@Query('provider') provider: unknown) {
    return this.oidcService.providerEndpoints(providerIdOf(provider));
  }
}

function logoutTokenOf(value: unknown): string {
  if (typeof value !== 'string' || !value.trim() || value.length > 16384) {
    throw coded(
      new BadRequestException('Missing logout_token'),
      ErrorCode.OIDC_LOGOUT_TOKEN_INVALID,
    );
  }
  return value;
}
