import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  BadRequestException,
  InternalServerErrorException,
  Logger,
  UnauthorizedException,
} from '@nestjs/common';
import { OidcService } from './oidc.service';
import { AuthService } from '../auth.service';
import { OidcConfigService } from './oidc-config.service';
import { OidcClientService } from './oidc-client.service';
import { OidcStateService } from './oidc-state.service';
import { OidcUserService } from './oidc-user.service';
import { TwoStepService } from '../two-step.service';
import { PrismaService } from '../../prisma/prisma.service';
import { UserStatus } from '../../generated/prisma/enums';
import { ErrorCode } from '../../common/errors/coded';
import type { OidcSignIn } from './oidc.types';

describe('OidcService redirects', () => {
  const APP_URL = 'https://notes.example.com';

  const providers: Record<string, { id: string; issuerUrl: string }> = {
    default: { id: 'default', issuerUrl: 'https://id.example.com/' },
    work: { id: 'work', issuerUrl: 'https://sso.example.org/realms/staff' },
  };
  const oidcConfigService = {
    getAppUrl: vi.fn(() => APP_URL),
    getProvider: vi.fn((id: string) => Promise.resolve(providers[id])),
    isEnabled: vi.fn(() => Promise.resolve(true)),
  };
  const oidcClientService = {
    generateState: vi.fn(() => 'state-1'),
    generatePKCE: vi.fn(() =>
      Promise.resolve({ codeVerifier: 'verifier', codeChallenge: 'challenge' }),
    ),
    buildAuthorizationUrl: vi.fn(() =>
      Promise.resolve('https://idp.example.com/authorize'),
    ),
    exchangeCodeForTokens: vi.fn(() =>
      Promise.resolve({
        access_token: 'idp-token',
        claims: () => ({ sub: 'sub-1', email: 'pat@example.com' }),
      }),
    ),
    fetchUserInfo: vi.fn(() =>
      Promise.resolve({ sub: 'sub-1', email: 'pat@example.com', name: 'Pat' }),
    ),
    exchangeMobileCode: vi.fn(() =>
      Promise.resolve({
        access_token: 'idp-token',
        claims: () => ({ sub: 'sub-1', email: 'pat@example.com' }),
      }),
    ),
    endpoints: vi.fn((providerId: string) =>
      Promise.resolve({
        authorizationEndpoint: `${providers[providerId].issuerUrl}/auth`,
        tokenEndpoint: `${providers[providerId].issuerUrl}/token`,
      }),
    ),
  };
  const oidcStateService = {
    storeState: vi.fn<OidcStateService['storeState']>(),
    getState: vi.fn(),
    deleteState: vi.fn(),
  };
  const oidcUserService = {
    linkUser: vi.fn(() => Promise.resolve({ id: 'user-1' })),
    findOrCreateUser: vi.fn(() =>
      Promise.resolve({
        id: 'user-1',
        email: 'pat@example.com',
        name: 'Pat',
        profileImage: null,
        isAdmin: false,
        status: UserStatus.active,
        createdAt: new Date(),
        updatedAt: new Date(),
      }),
    ),
  };
  const authService = {
    createTokenPair: vi.fn(() =>
      Promise.resolve({ access_token: 'access', refresh_token: 'refresh' }),
    ),
  };
  const user = {
    id: 'user-1',
    email: 'pat@example.com',
    name: 'Pat',
    profileImage: null,
    isAdmin: false,
    status: UserStatus.active as UserStatus,
    createdAt: new Date(),
    updatedAt: new Date(),
  };
  const prisma = {
    user: { findUnique: vi.fn(() => Promise.resolve(user)) },
  };
  // Like the real one: passes when two-step is off, else wants 123456.
  let twoStepOn = false;
  const twoStepService = {
    checkSignIn: vi.fn((_userId: string, code: string | undefined) => {
      if (!twoStepOn) return Promise.resolve();
      if (!code?.trim())
        return Promise.reject(
          new UnauthorizedException({ code: ErrorCode.TWO_STEP_REQUIRED }),
        );
      if (code !== '123456')
        return Promise.reject(
          new UnauthorizedException({ code: ErrorCode.TWO_STEP_CODE_WRONG }),
        );
      return Promise.resolve();
    }),
  };

  let service: OidcService;

  beforeEach(() => {
    vi.clearAllMocks();
    twoStepOn = false;
    vi.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
    service = new OidcService(
      authService as unknown as AuthService,
      oidcConfigService as unknown as OidcConfigService,
      oidcClientService as unknown as OidcClientService,
      oidcStateService as unknown as OidcStateService,
      oidcUserService as unknown as OidcUserService,
      twoStepService as unknown as TwoStepService,
      prisma as unknown as PrismaService,
    );
  });

  const storedRedirect = () => oidcStateService.storeState.mock.lastCall?.[2];

  const finishCallback = (
    redirectUrl?: string,
    linkUserId?: string,
    { sentTo = 'default', cameBackTo = 'default' } = {},
  ) => {
    oidcStateService.getState.mockReturnValue({
      state: 'state-1',
      codeVerifier: 'verifier',
      redirectUrl,
      linkUserId,
      providerId: sentTo,
      expiresAt: Date.now() + 60_000,
    });
    return service.handleCallback(
      `${APP_URL}/api/auth/oidc/callback?code=c&state=state-1`,
      'state-1',
      cameBackTo,
    );
  };
  const finishSignIn = (redirectUrl: string) =>
    finishCallback(redirectUrl) as Promise<OidcSignIn>;

  describe('when signing in starts', () => {
    it.each([
      ['/\\evil.com'],
      ['//evil.com'],
      ['https://evil.com'],
      ['https://evil.com/notes'],
      ['javascript:alert(1)'],
    ])('turns down %s', async (redirect) => {
      await expect(service.getAuthorizationUrl(redirect)).rejects.toThrow(
        BadRequestException,
      );
      expect(oidcStateService.storeState).not.toHaveBeenCalled();
    });

    it('keeps a path with its search and hash', async () => {
      await service.getAuthorizationUrl('/notes/abc?x=1#y');
      expect(storedRedirect()).toBe('/notes/abc?x=1#y');
    });

    it('keeps an encoded backslash as part of the path on this site', async () => {
      await service.getAuthorizationUrl('/%5Cevil.com');
      expect(storedRedirect()).toBe('/%5Cevil.com');
    });

    it('turns an address on this site into its path', async () => {
      await service.getAuthorizationUrl(`${APP_URL}/notes/abc?x=1#y`);
      expect(storedRedirect()).toBe('/notes/abc?x=1#y');
    });

    it('stores nothing when there is no redirect', async () => {
      await service.getAuthorizationUrl(undefined);
      expect(storedRedirect()).toBeUndefined();
    });
  });

  describe('when the provider sends the user back', () => {
    it.each([
      ['/\\evil.com'],
      ['//evil.com'],
      ['https://evil.com'],
      ['javascript:alert(1)'],
    ])('sends %s to the home page instead', async (redirect) => {
      expect((await finishSignIn(redirect)).redirectUrl).toBe('/');
    });

    it('returns to the stored path', async () => {
      expect((await finishSignIn('/notes/abc?x=1#y')).redirectUrl).toBe(
        '/notes/abc?x=1#y',
      );
    });
  });

  describe('when a signed-in person connects their account', () => {
    it('remembers who started it', async () => {
      await service.getAuthorizationUrl(undefined, 'user-1');
      expect(oidcStateService.storeState.mock.lastCall?.[3]).toBe('user-1');
    });

    it('links that person and signs no one in', async () => {
      expect(await finishCallback(undefined, 'user-1')).toEqual({
        linked: true,
      });
      expect(oidcUserService.linkUser).toHaveBeenCalledWith(
        'user-1',
        expect.objectContaining({ subject: 'sub-1' }),
        { issuer: 'https://id.example.com', isPrimary: true },
      );
      expect(oidcUserService.findOrCreateUser).not.toHaveBeenCalled();
      expect(authService.createTokenPair).not.toHaveBeenCalled();
    });
  });

  describe('with several providers', () => {
    it('sends the sign-in to the provider asked for', async () => {
      await service.getAuthorizationUrl(undefined, undefined, 'work');
      expect(oidcStateService.storeState.mock.lastCall?.[4]).toBe('work');
      expect(oidcClientService.buildAuthorizationUrl).toHaveBeenCalledWith(
        'state-1',
        'challenge',
        'work',
      );
    });

    it('turns down a provider that is not set up', async () => {
      await expect(
        service.getAuthorizationUrl(undefined, undefined, 'nope'),
      ).rejects.toThrow(BadRequestException);
      expect(oidcStateService.storeState).not.toHaveBeenCalled();
    });

    it('links the account under that provider’s issuer', async () => {
      await finishCallback('/', undefined, {
        sentTo: 'work',
        cameBackTo: 'work',
      });
      expect(oidcClientService.exchangeCodeForTokens).toHaveBeenCalledWith(
        expect.any(URL),
        'state-1',
        'verifier',
        'work',
      );
      expect(oidcUserService.findOrCreateUser).toHaveBeenCalledWith(
        expect.objectContaining({ subject: 'sub-1' }),
        { issuer: 'https://sso.example.org/realms/staff', isPrimary: false },
      );
    });

    it('turns down a sign-in that comes back to another provider’s callback', async () => {
      await expect(
        finishCallback('/', undefined, {
          sentTo: 'work',
          cameBackTo: 'default',
        }),
      ).rejects.toThrow(BadRequestException);
      expect(oidcStateService.deleteState).toHaveBeenCalledWith('state-1');
      expect(oidcClientService.exchangeCodeForTokens).not.toHaveBeenCalled();
    });

    it('signs the phone in with the provider it names', async () => {
      await service.exchangeMobileToken('idp-token', 'work');
      expect(oidcClientService.fetchUserInfo).toHaveBeenCalledWith(
        'idp-token',
        undefined,
        'work',
      );
      expect(oidcUserService.findOrCreateUser).toHaveBeenCalledWith(
        expect.anything(),
        { issuer: 'https://sso.example.org/realms/staff', isPrimary: false },
      );
    });
  });

  describe('when the phone signs in', () => {
    const checks = { codeVerifier: 'verifier', nonce: 'nonce-1' };

    /** How openid-client reports an error answer from the token endpoint. */
    const providerRefusal = () => {
      const body = {
        error: 'invalid_client',
        error_description: 'Client authentication failed',
      };
      return Object.assign(new Error('server responded with an error'), {
        ...body,
        cause: body,
      });
    };

    beforeEach(() => {
      vi.spyOn(Logger.prototype, 'error').mockImplementation(() => {});
    });

    it('redeems its code with the provider it names', async () => {
      const result = await service.exchangeMobileCode(
        'app-code',
        checks,
        'work',
      );

      expect(oidcClientService.exchangeMobileCode).toHaveBeenCalledWith(
        'app-code',
        checks,
        'work',
      );
      expect(oidcClientService.fetchUserInfo).toHaveBeenCalledWith(
        'idp-token',
        'sub-1',
        'work',
      );
      expect(oidcUserService.findOrCreateUser).toHaveBeenCalledWith(
        expect.anything(),
        { issuer: 'https://sso.example.org/realms/staff', isPrimary: false },
      );
      expect(result).toMatchObject({
        access_token: 'access',
        redirectUrl: '/',
      });
    });

    it('turns down a provider that is not set up', async () => {
      await expect(
        service.exchangeMobileCode('app-code', checks, 'nope'),
      ).rejects.toThrow(BadRequestException);
      expect(oidcClientService.exchangeMobileCode).not.toHaveBeenCalled();
    });

    it("passes the provider's own error text on", async () => {
      oidcClientService.exchangeMobileCode.mockRejectedValueOnce(
        providerRefusal(),
      );
      const error = await service
        .exchangeMobileCode('app-code', checks)
        .catch((e: unknown) => e);

      expect(error).toBeInstanceOf(InternalServerErrorException);
      expect(
        (error as InternalServerErrorException).getResponse(),
      ).toMatchObject({
        code: ErrorCode.OIDC_PROVIDER_ERROR,
        params: { detail: 'Client authentication failed' },
      });
    });

    it('turns down an account still waiting for approval', async () => {
      oidcUserService.findOrCreateUser.mockResolvedValueOnce({
        ...user,
        status: UserStatus.pending,
      } as never);
      await expect(
        service.exchangeMobileCode('app-code', checks),
      ).rejects.toThrow(UnauthorizedException);
      expect(authService.createTokenPair).not.toHaveBeenCalled();
    });

    it('lists the endpoints of the provider it names', async () => {
      expect(await service.providerEndpoints('work')).toEqual({
        authorizationEndpoint: 'https://sso.example.org/realms/staff/auth',
        tokenEndpoint: 'https://sso.example.org/realms/staff/token',
      });
      await expect(service.providerEndpoints('nope')).rejects.toThrow(
        BadRequestException,
      );
    });
  });

  describe('two-step on a provider sign-in', () => {
    // A real store, so the exchange code's life is the real one.
    let store: OidcStateService;
    let withStore: OidcService;

    beforeEach(() => {
      store = new OidcStateService();
      withStore = new OidcService(
        authService as unknown as AuthService,
        oidcConfigService as unknown as OidcConfigService,
        oidcClientService as unknown as OidcClientService,
        store,
        oidcUserService as unknown as OidcUserService,
        twoStepService as unknown as TwoStepService,
        prisma as unknown as PrismaService,
      );
    });
    afterEach(() => {
      store.onModuleDestroy();
      vi.useRealTimers();
    });

    const codeOf = (error: unknown) =>
      (
        (error as UnauthorizedException).getResponse() as {
          code?: string;
        }
      ).code;

    it('makes no tokens when the provider sends the person back', async () => {
      expect(await finishSignIn('/notes')).toEqual({
        userId: 'user-1',
        redirectUrl: '/notes',
      });
      expect(authService.createTokenPair).not.toHaveBeenCalled();
    });

    it('signs an account without an authenticator app straight in, once', async () => {
      const code = withStore.createExchangeCode({
        userId: 'user-1',
        redirectUrl: '/notes',
      });
      const result = await withStore.exchangeCode(code);
      expect(result).toMatchObject({
        access_token: 'access',
        refresh_token: 'refresh',
        redirectUrl: '/notes',
        user: { id: 'user-1', email: 'pat@example.com' },
      });
      await expect(withStore.exchangeCode(code)).rejects.toThrow(
        BadRequestException,
      );
    });

    it('asks for the code, keeps the exchange code, and signs in with it', async () => {
      twoStepOn = true;
      const code = withStore.createExchangeCode({
        userId: 'user-1',
        redirectUrl: '/',
      });

      const missing = await withStore
        .exchangeCode(code)
        .catch((e: unknown) => e);
      expect(missing).toBeInstanceOf(UnauthorizedException);
      expect(codeOf(missing)).toBe(ErrorCode.TWO_STEP_REQUIRED);

      const wrong = await withStore
        .exchangeCode(code, '000000')
        .catch((e: unknown) => e);
      expect(codeOf(wrong)).toBe(ErrorCode.TWO_STEP_CODE_WRONG);
      expect(authService.createTokenPair).not.toHaveBeenCalled();

      await expect(
        withStore.exchangeCode(code, '123456'),
      ).resolves.toMatchObject({ access_token: 'access' });
      expect(twoStepService.checkSignIn).toHaveBeenLastCalledWith(
        'user-1',
        '123456',
      );
      await expect(withStore.exchangeCode(code, '123456')).rejects.toThrow(
        BadRequestException,
      );
    });

    it('gives a few minutes to type the code, but no more', async () => {
      vi.useFakeTimers();
      twoStepOn = true;
      const code = withStore.createExchangeCode({
        userId: 'user-1',
        redirectUrl: '/',
      });
      await expect(withStore.exchangeCode(code)).rejects.toThrow(
        UnauthorizedException,
      );
      vi.advanceTimersByTime(3 * 60 * 1000);
      // Asking again doesn't keep it longer.
      await expect(withStore.exchangeCode(code)).rejects.toThrow(
        UnauthorizedException,
      );
      vi.advanceTimersByTime(2 * 60 * 1000 + 1);
      await expect(withStore.exchangeCode(code, '123456')).rejects.toThrow(
        BadRequestException,
      );
    });

    it('turns down an account still waiting for approval', async () => {
      prisma.user.findUnique.mockResolvedValueOnce({
        ...user,
        status: UserStatus.pending,
      });
      const code = withStore.createExchangeCode({
        userId: 'user-1',
        redirectUrl: '/',
      });
      await expect(withStore.exchangeCode(code)).rejects.toThrow(
        UnauthorizedException,
      );
      expect(authService.createTokenPair).not.toHaveBeenCalled();
    });

    it('asks the phone for the code too', async () => {
      twoStepOn = true;
      const missing = await withStore
        .exchangeMobileToken('idp-token')
        .catch((e: unknown) => e);
      expect(codeOf(missing)).toBe(ErrorCode.TWO_STEP_REQUIRED);
      expect(authService.createTokenPair).not.toHaveBeenCalled();

      await expect(
        withStore.exchangeMobileToken('idp-token', 'default', '123456'),
      ).resolves.toMatchObject({ access_token: 'access', redirectUrl: '/' });
    });

    it("goes on with a login code after redeeming the phone's code", async () => {
      twoStepOn = true;
      const missing = await withStore
        .exchangeMobileCode('app-code', { codeVerifier: 'verifier' }, 'work')
        .catch((e: unknown) => e);
      expect(codeOf(missing)).toBe(ErrorCode.TWO_STEP_REQUIRED);
      expect(authService.createTokenPair).not.toHaveBeenCalled();
      const { loginCode } = (
        missing as UnauthorizedException
      ).getResponse() as {
        loginCode?: string;
      };
      expect(loginCode).toEqual(expect.any(String));

      const wrong = await withStore
        .exchangeCode(loginCode!, '000000')
        .catch((e: unknown) => e);
      expect(codeOf(wrong)).toBe(ErrorCode.TWO_STEP_CODE_WRONG);
      await expect(
        withStore.exchangeCode(loginCode!, '123456'),
      ).resolves.toMatchObject({ access_token: 'access', redirectUrl: '/' });
      // The provider's code is redeemed once.
      expect(oidcClientService.exchangeMobileCode).toHaveBeenCalledTimes(1);
    });
  });
});
