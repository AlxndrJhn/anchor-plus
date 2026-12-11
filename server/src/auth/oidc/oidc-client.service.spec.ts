import { beforeEach, describe, expect, it, vi } from 'vitest';
import { Logger } from '@nestjs/common';
import {
  authorizationCodeGrant,
  ClientError,
  discovery,
  skipStateCheck,
} from 'openid-client';
import { OidcClientService } from './oidc-client.service';
import { OidcConfigService } from './oidc-config.service';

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
