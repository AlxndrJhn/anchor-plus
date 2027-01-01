import {
  afterAll,
  afterEach,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
  vi,
} from 'vitest';
import request from 'supertest';
import { Configuration, type TokenEndpointResponse } from 'openid-client';
import { OidcClientService } from 'src/auth/oidc/oidc-client.service';
import { totpCode } from 'src/auth/utils/totp';
import { Actor, bodyOf, createE2EApp, E2EApp } from '../support';

const ISSUER = 'http://auth.e2e.test';
const STEP_MS = 30_000;
const currentStep = () => Math.floor(Date.now() / STEP_MS);

interface Refusal {
  code: string;
  loginCode?: string;
  params?: Record<string, string>;
}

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

/**
 * The phone app signing in through a provider, which is stubbed at its
 * edges: discovery answers with fixed metadata, and the token and userinfo
 * calls answer for one person.
 */
describe('signing in through a provider on the phone', () => {
  let ctx: E2EApp;
  let user: Actor;

  beforeAll(async () => {
    ctx = await createE2EApp();
  });

  afterAll(async () => {
    await ctx.close();
  });

  beforeEach(async () => {
    await ctx.resetDb();
    user = await ctx.registerUser('Person');
    await ctx.prisma.settings.createMany({
      data: [
        { key: 'oidc_enabled', value: 'true' },
        { key: 'oidc_provider_name', value: 'Keycloak' },
        { key: 'oidc_issuer_url', value: ISSUER },
        { key: 'oidc_client_id', value: 'anchor' },
        { key: 'oidc_client_secret', value: 'client-secret' },
      ],
    });
    const client = ctx.get(OidcClientService);
    vi.spyOn(client, 'getConfiguration').mockResolvedValue(
      new Configuration(
        {
          issuer: ISSUER,
          authorization_endpoint: `${ISSUER}/auth`,
          token_endpoint: `${ISSUER}/token`,
        },
        'anchor',
        'client-secret',
      ),
    );
    vi.spyOn(client, 'exchangeMobileCode').mockResolvedValue({
      access_token: 'idp-access-token',
      claims: () => ({ sub: 'sub-1', email: user.email }),
    } as unknown as TokenEndpointResponse);
    vi.spyOn(client, 'fetchUserInfo').mockResolvedValue({
      sub: 'sub-1',
      email: user.email,
      email_verified: true,
      name: 'Person',
    });
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  const phoneSignIn = (body: Record<string, string> = {}) =>
    request(ctx.http)
      .post('/api/auth/oidc/exchange/mobile-code')
      .send({ code: 'app-code', code_verifier: 'verifier', ...body });

  it('redeems the code on the server', async () => {
    const exchange = vi.spyOn(ctx.get(OidcClientService), 'exchangeMobileCode');
    const session = bodyOf<{ access_token: string }>(
      await phoneSignIn({ nonce: 'nonce-1', iss: ISSUER }).expect(201),
    );

    await request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${session.access_token}`)
      .expect(200);
    expect(exchange).toHaveBeenCalledWith(
      'app-code',
      { codeVerifier: 'verifier', nonce: 'nonce-1', iss: ISSUER },
      'default',
    );
  });

  it('turns down a request without the PKCE verifier', async () => {
    const res = await request(ctx.http)
      .post('/api/auth/oidc/exchange/mobile-code')
      .send({ code: 'app-code' })
      .expect(400);
    expect(bodyOf<Refusal>(res).code).toBe('OIDC_CALLBACK_INVALID');
  });

  it('turns down a provider that is not set up', async () => {
    const res = await phoneSignIn({ provider: 'nope' }).expect(400);
    expect(bodyOf<Refusal>(res).code).toBe('OIDC_PROVIDER_NOT_FOUND');
  });

  it('asks for the authenticator code, then signs in with the login code', async () => {
    const setup = bodyOf<{ secret: string }>(
      await user.http
        .post('/api/auth/two-step/setup')
        .send({ password: 'password-123' })
        .expect(200),
    );
    await user.http
      .post('/api/auth/two-step/enable')
      .send({ code: totpCode(setup.secret, currentStep()) })
      .expect(200);

    const refusal = bodyOf<Refusal>(await phoneSignIn().expect(401));
    expect(refusal.code).toBe('TWO_STEP_REQUIRED');
    expect(refusal.loginCode).toEqual(expect.any(String));

    const res = await request(ctx.http)
      .post('/api/auth/oidc/exchange')
      .send({
        code: refusal.loginCode,
        totp: totpCode(setup.secret, currentStep() + 1),
      })
      .expect(201);
    await request(ctx.http)
      .get('/api/auth/me')
      .set(
        'Authorization',
        `Bearer ${bodyOf<{ access_token: string }>(res).access_token}`,
      )
      .expect(200);
  });

  it("hands on the provider's own error text", async () => {
    vi.spyOn(ctx.get(OidcClientService), 'exchangeMobileCode')
      .mockReset()
      .mockRejectedValue(providerRefusal());

    const refusal = bodyOf<Refusal>(await phoneSignIn().expect(500));

    expect(refusal.code).toBe('OIDC_PROVIDER_ERROR');
    expect(refusal.params).toEqual({ detail: 'Client authentication failed' });
  });

  it("refuses the provider's access token, which older apps send", async () => {
    const res = await request(ctx.http)
      .post('/api/auth/oidc/exchange/mobile')
      .send({ access_token: 'idp-access-token' })
      .expect(426);

    expect(res.body).toMatchObject({ code: 'APP_OUTDATED' });
    expect(res.body).not.toHaveProperty('access_token');
  });

  it("lists the provider's endpoints, so the phone needs no discovery", async () => {
    const res = await request(ctx.http)
      .get('/api/auth/oidc/endpoints')
      .expect(200);

    expect(res.body).toEqual({
      authorizationEndpoint: `${ISSUER}/auth`,
      tokenEndpoint: `${ISSUER}/token`,
    });
  });
});
