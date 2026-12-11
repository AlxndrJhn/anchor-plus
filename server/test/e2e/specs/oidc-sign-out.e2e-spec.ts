import * as http from 'http';
import type { AddressInfo } from 'net';
import { randomUUID } from 'crypto';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import request from 'supertest';
import { exportJWK, generateKeyPair, SignJWT, type JWK } from 'jose';
import { OidcService } from 'src/auth/oidc/oidc.service';
import type { ProviderSession } from 'src/auth/oidc/oidc.types';
import { bodyOf, createE2EApp, E2EApp } from '../support';

const CLIENT_ID = 'anchor-web';
const BACKCHANNEL_LOGOUT_EVENT =
  'http://schemas.openid.net/event/backchannel-logout';

/** A provider with a discovery document, signing keys and a sign-out page. */
async function startProvider() {
  const { publicKey, privateKey } = await generateKeyPair('RS256');
  const jwk: JWK = { ...(await exportJWK(publicKey)), kid: 'k1', alg: 'RS256' };
  let issuer = '';
  const server = http.createServer((req, res) => {
    res.setHeader('content-type', 'application/json');
    if (req.url === '/.well-known/openid-configuration') {
      res.end(
        JSON.stringify({
          issuer,
          authorization_endpoint: `${issuer}/authorize`,
          token_endpoint: `${issuer}/token`,
          end_session_endpoint: `${issuer}/logout`,
          jwks_uri: `${issuer}/jwks`,
          response_types_supported: ['code'],
          subject_types_supported: ['public'],
          id_token_signing_alg_values_supported: ['RS256'],
        }),
      );
    } else if (req.url === '/jwks') {
      res.end(JSON.stringify({ keys: [jwk] }));
    } else {
      res.statusCode = 404;
      res.end('{}');
    }
  });
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  issuer = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;

  const logoutToken = (claims: Record<string, unknown>) =>
    new SignJWT({ events: { [BACKCHANNEL_LOGOUT_EVENT]: {} }, ...claims })
      .setProtectedHeader({ alg: 'RS256', kid: 'k1' })
      .setIssuer(issuer)
      .setAudience(CLIENT_ID)
      .setIssuedAt()
      .setJti(randomUUID())
      .sign(privateKey);

  return {
    issuer,
    logoutToken,
    close: () => new Promise<void>((resolve) => server.close(() => resolve())),
  };
}

describe('signing out of Anchor+ and the provider together', () => {
  let ctx: E2EApp;
  let provider: Awaited<ReturnType<typeof startProvider>>;

  beforeAll(async () => {
    provider = await startProvider();
    ctx = await createE2EApp();
  });

  afterAll(async () => {
    await ctx.close();
    await provider.close();
  });

  const useProvider = async ({ syncSignOut }: { syncSignOut: boolean }) => {
    for (const [key, value] of Object.entries({
      oidc_enabled: 'true',
      oidc_provider_name: 'Test ID',
      oidc_issuer_url: provider.issuer,
      oidc_client_id: CLIENT_ID,
      oidc_sync_sign_out: String(syncSignOut),
    })) {
      await ctx.prisma.settings.upsert({
        where: { key },
        update: { value },
        create: { key, value },
      });
    }
  };

  /** A person who signed in with the provider, as its callback leaves them. */
  const providerSignIn = async (
    session: Omit<ProviderSession, 'providerId'>,
  ) => {
    const user = await ctx.registerUser();
    await ctx.prisma.oidcIdentity.create({
      data: { userId: user.id, issuer: provider.issuer, subject: user.id },
    });
    const code = ctx.get(OidcService).createExchangeCode({
      userId: user.id,
      redirectUrl: '/notes',
      provider: { providerId: 'default', ...session },
    });
    const res = await request(ctx.http)
      .post('/api/auth/oidc/exchange')
      .send({ code })
      .expect(201);
    return {
      user,
      ...bodyOf<{ access_token: string; refresh_token: string }>(res),
    };
  };

  const logout = (refreshToken: string) =>
    request(ctx.http)
      .post('/api/auth/logout')
      .send({ refreshToken })
      .expect(200);

  const backChannelLogout = (logoutToken: string) =>
    request(ctx.http)
      .post('/api/auth/oidc/backchannel-logout')
      .type('form')
      .send({ logout_token: logoutToken });

  beforeEach(async () => {
    await ctx.resetDb();
  });

  it('sends the browser on to the provider sign-out page', async () => {
    await useProvider({ syncSignOut: true });
    const { user, refresh_token } = await providerSignIn({
      sid: 'provider-session',
      idToken: 'the-id-token',
    });

    const res = await logout(refresh_token);
    const { providerSignOut } = bodyOf<{
      providerSignOut: { url: string; idTokenHint: string };
    }>(res);
    expect(providerSignOut.idTokenHint).toBe('the-id-token');
    const url = new URL(providerSignOut.url);
    expect(url.href.startsWith(`${provider.issuer}/logout?`)).toBe(true);
    expect(url.searchParams.get('id_token_hint')).toBe('the-id-token');
    expect(url.searchParams.get('state')).toBe('signed-out');
    expect(url.searchParams.get('post_logout_redirect_uri')).toMatch(
      /\/api\/auth\/oidc\/callback$/,
    );
    expect(
      await ctx.prisma.refreshToken.count({
        where: { userId: user.id, oidcProviderId: { not: null } },
      }),
    ).toBe(0);
  });

  it('leaves the provider alone while the setting is off', async () => {
    await useProvider({ syncSignOut: false });
    const { refresh_token } = await providerSignIn({ idToken: 'the-id-token' });
    expect(bodyOf(await logout(refresh_token))).toEqual({});
  });

  it('sends people back from the provider sign-out to the sign-in page', async () => {
    const res = await request(ctx.http)
      .get('/api/auth/oidc/callback?state=signed-out')
      .expect(302);
    expect(res.headers.location).toMatch(/\/login$/);
  });

  it('ends the sessions of a provider sign-in the provider signs out', async () => {
    await useProvider({ syncSignOut: true });
    const signedOut = await providerSignIn({
      sid: 'provider-session',
      idToken: 'the-id-token',
    });
    const otherSignIn = await providerSignIn({
      sid: 'another-session',
      idToken: 'another-id-token',
    });

    await backChannelLogout(
      await provider.logoutToken({ sid: 'provider-session' }),
    ).expect(200);

    // Its access token stops working at once, and it can't refresh.
    await request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${signedOut.access_token}`)
      .expect(401);
    await request(ctx.http)
      .post('/api/auth/refresh')
      .send({ refresh_token: signedOut.refresh_token })
      .expect(401);
    // Someone else's session stays.
    await request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${otherSignIn.access_token}`)
      .expect(200);
  });

  it('ends every provider session of the person it names, not their password ones', async () => {
    await useProvider({ syncSignOut: true });
    const { user, refresh_token } = await providerSignIn({
      idToken: 'the-id-token',
    });
    const passwordSession = await request(ctx.http)
      .post('/api/auth/login')
      .send({ email: user.email, password: 'password-123' })
      .expect(200);

    await backChannelLogout(
      await provider.logoutToken({ sub: user.id }),
    ).expect(200);

    await request(ctx.http)
      .post('/api/auth/refresh')
      .send({ refresh_token })
      .expect(401);
    await request(ctx.http)
      .post('/api/auth/refresh')
      .send({
        refresh_token: bodyOf<{ refresh_token: string }>(passwordSession)
          .refresh_token,
      })
      .expect(200);
  });

  it('turns down a logout token it cannot verify, or while the setting is off', async () => {
    await useProvider({ syncSignOut: true });
    const forged = await new SignJWT({
      events: { [BACKCHANNEL_LOGOUT_EVENT]: {} },
      sid: 'provider-session',
    })
      .setProtectedHeader({ alg: 'RS256', kid: 'k1' })
      .setIssuer(provider.issuer)
      .setAudience(CLIENT_ID)
      .setIssuedAt()
      .setJti(randomUUID())
      .sign((await generateKeyPair('RS256')).privateKey);
    const res = await backChannelLogout(forged).expect(400);
    expect(bodyOf<{ code: string }>(res).code).toBe(
      'OIDC_LOGOUT_TOKEN_INVALID',
    );

    await useProvider({ syncSignOut: false });
    const off = await backChannelLogout(
      await provider.logoutToken({ sid: 'provider-session' }),
    ).expect(400);
    expect(bodyOf<{ code: string }>(off).code).toBe('OIDC_SIGN_OUT_SYNC_OFF');
  });
});
