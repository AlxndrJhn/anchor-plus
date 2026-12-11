import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { Logger } from '@nestjs/common';
import {
  authorizationCodeGrant,
  ClientError,
  Configuration,
  discovery,
  skipStateCheck,
} from 'openid-client';
import { exportJWK, generateKeyPair, SignJWT, type JWK } from 'jose';
import { OidcClientService } from './oidc-client.service';
import { OidcConfigService } from './oidc-config.service';
import { BACKCHANNEL_LOGOUT_EVENT, SIGNED_OUT_STATE } from './oidc.constants';
import { ErrorCode } from '../../common/errors/coded';

vi.mock('openid-client', async (importOriginal) => ({
  ...(await importOriginal<typeof import('openid-client')>()),
  discovery: vi.fn(),
  authorizationCodeGrant: vi.fn(),
}));

/** The admin's "Test" button: what it says about each issuer URL. */
describe('OidcClientService.testIssuer', () => {
  const discover = vi.mocked(discovery);
  let service: OidcClientService;

  beforeEach(() => {
    vi.clearAllMocks();
    vi.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
    service = new OidcClientService({
      getOidcCallbackUrl: () => 'https://notes.example.com/cb',
    } as unknown as OidcConfigService);
  });

  it('reports the issuer and PKCE support', async () => {
    discover.mockResolvedValue({
      serverMetadata: () => ({
        issuer: 'https://id.example.com',
        code_challenge_methods_supported: ['S256'],
      }),
    } as never);
    expect(await service.testIssuer('https://id.example.com')).toEqual({
      ok: true,
      issuer: 'https://id.example.com',
      supportsPkce: true,
    });
  });

  it('offers the issuer the provider publishes when it differs', async () => {
    discover.mockRejectedValue(
      new ClientError('mismatch', {
        cause: {
          attribute: 'issuer',
          body: { issuer: 'https://id.example.com/' },
        },
      }),
    );
    expect(await service.testIssuer('https://id.example.com/x')).toMatchObject({
      ok: false,
      issuer: 'https://id.example.com/',
    });
  });

  it('explains localhost inside Docker when nothing answers', async () => {
    discover.mockRejectedValue(
      new TypeError('fetch failed', {
        cause: Object.assign(new AggregateError([]), { code: 'ECONNREFUSED' }),
      }),
    );
    const result = await service.testIssuer('http://localhost:1411');
    expect(result.ok).toBe(false);
    expect(!result.ok && result.message).toMatch(/Docker/);
  });

  it('turns down something that is not a URL without fetching', async () => {
    expect((await service.testIssuer('id.example.com')).ok).toBe(false);
    expect(discover).not.toHaveBeenCalled();
  });
});

/** The phone app's sign-in, finished on the server. */
describe('OidcClientService for the phone app', () => {
  const discover = vi.mocked(discovery);
  const grant = vi.mocked(authorizationCodeGrant);
  const config = {
    serverMetadata: () => ({
      issuer: 'http://id.lan',
      authorization_endpoint: 'http://id.lan/auth',
      token_endpoint: 'http://id.lan/token',
    }),
  };
  let provider: Record<string, string | undefined>;
  let service: OidcClientService;

  beforeEach(() => {
    vi.clearAllMocks();
    discover.mockResolvedValue(config as never);
    grant.mockResolvedValue({ access_token: 'idp-token' } as never);
    provider = {
      id: 'work',
      issuerUrl: 'http://id.lan',
      clientId: 'anchor-web',
      clientSecret: 'secret',
    };
    service = new OidcClientService({
      getProvider: () => Promise.resolve(provider),
      getOidcCallbackUrl: () => 'https://notes.example.com/cb/work',
    } as unknown as OidcConfigService);
  });

  it('redeems the code with the client secret, at the phone redirect URI', async () => {
    await service.exchangeMobileCode(
      'app-code',
      { codeVerifier: 'verifier', nonce: 'nonce-1', iss: 'http://id.lan' },
      'work',
    );

    const [issuer, clientId, metadata, , options] = discover.mock.lastCall!;
    expect(issuer.href).toBe('http://id.lan/');
    expect(clientId).toBe('anchor-web');
    expect(metadata).toMatchObject({
      redirect_uris: ['anchor://oidc/callback'],
    });
    // A plain-http provider on the local network is allowed.
    expect(options?.execute).toHaveLength(1);

    const [, currentUrl, checks] = grant.mock.lastCall!;
    const url = currentUrl as URL;
    expect(url.protocol).toBe('anchor:');
    expect(url.searchParams.get('code')).toBe('app-code');
    expect(url.searchParams.get('iss')).toBe('http://id.lan');
    expect(checks).toEqual({
      expectedState: skipStateCheck,
      pkceCodeVerifier: 'verifier',
      expectedNonce: 'nonce-1',
    });
  });

  it("uses the phone app's own public client when it has one", async () => {
    provider.mobileClientId = 'anchor-phone';

    await service.exchangeMobileCode('app-code', { codeVerifier: 'v' });

    expect(discover.mock.lastCall?.[1]).toBe('anchor-phone');
    const [, currentUrl, checks] = grant.mock.lastCall!;
    const url = currentUrl as URL;
    expect(url.searchParams.has('iss')).toBe(false);
    expect(checks).not.toHaveProperty('expectedNonce');
  });

  it("lists the provider's endpoints from its discovery", async () => {
    expect(await service.endpoints('work')).toEqual({
      authorizationEndpoint: 'http://id.lan/auth',
      tokenEndpoint: 'http://id.lan/token',
    });
  });
});

describe('OidcClientService signing out with the provider', () => {
  const discover = vi.mocked(discovery);
  const issuer = 'https://id.example.com';
  const jwksUri = `${issuer}/jwks`;
  const provider = {
    id: 'default',
    clientId: 'anchor-web',
    mobileClientId: 'anchor-phone',
    clientSecret: 'a-client-secret-long-enough-for-hs256',
    issuerUrl: issuer,
  };
  let service: OidcClientService;
  let privateKey: CryptoKey;
  let publicJwk: JWK;

  const useMetadata = (extra: Record<string, unknown> = {}) =>
    discover.mockResolvedValue(
      new Configuration(
        {
          issuer,
          authorization_endpoint: `${issuer}/authorize`,
          token_endpoint: `${issuer}/token`,
          jwks_uri: jwksUri,
          ...extra,
        },
        provider.clientId,
      ),
    );

  const logoutToken = (
    claims: Record<string, unknown> = {},
    { key, alg }: { key?: CryptoKey | Uint8Array; alg?: string } = {},
  ) =>
    new SignJWT({
      events: { [BACKCHANNEL_LOGOUT_EVENT]: {} },
      sid: 'provider-session',
      sub: 'subject-1',
      ...claims,
    })
      .setProtectedHeader({ alg: alg ?? 'RS256', kid: 'k1' })
      .setIssuer(issuer)
      .setAudience(provider.clientId)
      .setIssuedAt()
      .setJti(crypto.randomUUID())
      .sign(key ?? privateKey);

  beforeEach(async () => {
    vi.clearAllMocks();
    const pair = await generateKeyPair('RS256');
    privateKey = pair.privateKey;
    publicJwk = { ...(await exportJWK(pair.publicKey)), kid: 'k1' };
    vi.stubGlobal(
      'fetch',
      vi.fn(() =>
        Promise.resolve(
          new Response(JSON.stringify({ keys: [publicJwk] }), {
            headers: { 'content-type': 'application/json' },
          }),
        ),
      ),
    );
    service = new OidcClientService({
      getProvider: () => Promise.resolve(provider),
      getOidcCallbackUrl: () =>
        'https://notes.example.com/api/auth/oidc/callback',
    } as unknown as OidcConfigService);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('builds the sign-out page with the ID token, back to the callback URL', async () => {
    useMetadata({ end_session_endpoint: `${issuer}/logout` });
    const signOut = await service.signOutOf('default', 'id-token-1');
    expect(signOut).toMatchObject({
      idTokenHint: 'id-token-1',
      endSessionEndpoint: `${issuer}/logout`,
      authorizationEndpoint: `${issuer}/authorize`,
      tokenEndpoint: `${issuer}/token`,
    });
    const url = new URL(signOut!.url);
    expect(url.origin + url.pathname).toBe(`${issuer}/logout`);
    expect(Object.fromEntries(url.searchParams)).toEqual({
      id_token_hint: 'id-token-1',
      post_logout_redirect_uri:
        'https://notes.example.com/api/auth/oidc/callback',
      state: SIGNED_OUT_STATE,
      client_id: provider.clientId,
    });
  });

  it('has no sign-out page for a provider without one', async () => {
    useMetadata();
    expect(await service.signOutOf('default', 'id-token-1')).toBeUndefined();
  });

  it('accepts a logout token signed with the provider keys', async () => {
    useMetadata();
    expect(
      await service.verifyLogoutToken('default', await logoutToken()),
    ).toEqual({ sub: 'subject-1', sid: 'provider-session' });
  });

  it('accepts one signed with the client secret', async () => {
    useMetadata();
    const token = await logoutToken(
      {},
      {
        key: new TextEncoder().encode(provider.clientSecret),
        alg: 'HS256',
      },
    );
    expect(await service.verifyLogoutToken('default', token)).toEqual({
      sub: 'subject-1',
      sid: 'provider-session',
    });
  });

  it.each([
    [
      'another key',
      async () =>
        logoutToken({}, { key: (await generateKeyPair('RS256')).privateKey }),
    ],
    ['no logout event', () => logoutToken({ events: {} })],
    ['a nonce', () => logoutToken({ nonce: 'n' })],
    [
      'neither person nor session',
      () => logoutToken({ sub: undefined, sid: undefined }),
    ],
    ['not a JWT at all', () => Promise.resolve('nonsense')],
  ])('refuses a logout token with %s', async (_, make) => {
    useMetadata();
    const token = await make();
    await expect(
      service.verifyLogoutToken('default', token),
    ).rejects.toMatchObject({
      response: { code: ErrorCode.OIDC_LOGOUT_TOKEN_INVALID },
    });
  });

  it('checks the phone ID token against the phone client', async () => {
    useMetadata();
    const idToken = await new SignJWT({ sid: 'phone-session' })
      .setProtectedHeader({ alg: 'RS256', kid: 'k1' })
      .setIssuer(issuer)
      .setAudience(provider.mobileClientId)
      .setSubject('subject-1')
      .setIssuedAt()
      .setExpirationTime('5m')
      .sign(privateKey);
    expect(await service.verifyIdToken('default', idToken)).toEqual({
      sub: 'subject-1',
      sid: 'phone-session',
    });
  });
});
