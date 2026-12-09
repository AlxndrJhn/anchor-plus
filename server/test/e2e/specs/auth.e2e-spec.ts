import {
  afterAll,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
  vi,
} from 'vitest';
import request from 'supertest';
import { JwtService } from '@nestjs/jwt';
import { AuthService } from 'src/auth/auth.service';
import { totpCode } from 'src/auth/utils/totp';
import { REFRESH_TOKEN_REUSE_WINDOW_MS } from 'src/auth/constants/auth.constants';
import { Actor, bodyOf, createE2EApp, E2EApp } from '../support';

interface TokenPair {
  access_token: string;
  refresh_token: string;
}

describe('auth token refresh', () => {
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
    user = await ctx.registerUser();
  });

  const login = async (): Promise<TokenPair> => {
    const res = await request(ctx.http)
      .post('/api/auth/login')
      .send({ email: user.email, password: 'password-123' })
      .expect(200);
    return bodyOf<TokenPair>(res);
  };

  const refresh = (refreshToken: string) =>
    request(ctx.http)
      .post('/api/auth/refresh')
      .send({ refresh_token: refreshToken });

  it('hands out a new pair that works', async () => {
    const { refresh_token } = await login();

    const res = await refresh(refresh_token).expect(200);
    const next = bodyOf<TokenPair>(res);

    expect(next.refresh_token).not.toBe(refresh_token);
    await request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${next.access_token}`)
      .expect(200);
    await refresh(next.refresh_token).expect(200);
  });

  it('accepts the old token again when the first reply was lost', async () => {
    const { refresh_token } = await login();
    await refresh(refresh_token).expect(200);

    const res = await refresh(refresh_token).expect(200);
    await refresh(bodyOf<TokenPair>(res).refresh_token).expect(200);

    const old = await ctx.prisma.refreshToken.findUniqueOrThrow({
      where: { token: refresh_token },
    });
    expect(old.expiresAt.getTime()).toBeLessThanOrEqual(
      Date.now() + REFRESH_TOKEN_REUSE_WINDOW_MS,
    );
  });

  it('rejects the old token after the reuse window', async () => {
    const { refresh_token } = await login();
    await refresh(refresh_token).expect(200);

    await ctx.prisma.refreshToken.update({
      where: { token: refresh_token },
      data: { expiresAt: new Date(Date.now() - 1000) },
    });

    await refresh(refresh_token).expect(401);
  });

  it('answers two refreshes with the same token at once', async () => {
    const { refresh_token } = await login();

    const [a, b] = await Promise.all([
      refresh(refresh_token),
      refresh(refresh_token),
    ]);

    expect(a.status).toBe(200);
    expect(b.status).toBe(200);
  });
});

describe('signing out everywhere', () => {
  let ctx: E2EApp;
  let user: Actor;
  let admin: Actor;

  beforeAll(async () => {
    ctx = await createE2EApp();
  });

  afterAll(async () => {
    await ctx.close();
  });

  beforeEach(async () => {
    await ctx.resetDb();
    admin = await ctx.registerUser('Admin');
    await ctx.prisma.user.update({
      where: { id: admin.id },
      data: { isAdmin: true },
    });
    user = await ctx.registerUser();
  });

  const login = async (): Promise<TokenPair> =>
    bodyOf<TokenPair>(
      await request(ctx.http)
        .post('/api/auth/login')
        .send({ email: user.email, password: 'password-123' })
        .expect(200),
    );
  const refresh = (refreshToken: string) =>
    request(ctx.http)
      .post('/api/auth/refresh')
      .send({ refresh_token: refreshToken });
  const me = (accessToken: string) =>
    request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${accessToken}`);
  const resetSignInSecurity = () =>
    admin.http.post(`/api/admin/users/${user.id}/reset-sign-in-security`);
  const realDelay = (ms: number) =>
    new Promise<void>((resolve) => setTimeout(resolve, ms));

  it('ends open access tokens when an admin resets sign-in security', async () => {
    const phone = await login();
    await me(phone.access_token).expect(200);

    await resetSignInSecurity().expect(204);

    await me(phone.access_token).expect(401);
    await me(user.token).expect(401);
    await refresh(phone.refresh_token).expect(401);
    // Signing in again works as before.
    await me((await login()).access_token).expect(200);
  });

  it('ends other devices when an authenticator is turned on, and keeps this one', async () => {
    const thisDevice = await login();
    const laptop = await login();
    const { secret } = bodyOf<{ secret: string }>(
      await request(ctx.http)
        .post('/api/auth/two-step/setup')
        .set('Authorization', `Bearer ${thisDevice.access_token}`)
        .send({ password: 'password-123' })
        .expect(200),
    );
    const code = totpCode(secret, Math.floor(Date.now() / 30_000));

    await request(ctx.http)
      .post('/api/auth/two-step/enable')
      .set('Authorization', `Bearer ${thisDevice.access_token}`)
      .send({ code, refreshToken: thisDevice.refresh_token })
      .expect(200);

    await me(laptop.access_token).expect(401);
    await refresh(laptop.refresh_token).expect(401);
    // This device refreshes into a new access token, as the apps do on a 401.
    await me(thisDevice.access_token).expect(401);
    const next = bodyOf<TokenPair>(
      await refresh(thisDevice.refresh_token).expect(200),
    );
    await me(next.access_token).expect(200);
  });

  it('keeps the other devices signed in when one session is signed out', async () => {
    const phone = await login();
    const laptop = await login();
    const laptopId = (await ctx.prisma.refreshToken.findUnique({
      where: { token: laptop.refresh_token },
    }))!.sessionId;

    await request(ctx.http)
      .delete(`/api/auth/sessions/${laptopId}`)
      .set('Authorization', `Bearer ${phone.access_token}`)
      .expect(204);

    await refresh(laptop.refresh_token).expect(401);
    await me(phone.access_token).expect(200);
    await me(user.token).expect(200);
    await refresh(phone.refresh_token).expect(200);
  });

  it('keeps no session alive when a reset lands in the middle of a refresh', async () => {
    const session = await login();
    const auth = ctx.get(AuthService);
    let reset: Promise<number> | undefined;
    const hook = vi
      .spyOn(auth, 'createTokenPair')
      .mockImplementationOnce(async (...args) => {
        // The refresh token has been read and found good; now the admin
        // resets. It waits for this refresh to finish, so don't wait for it
        // forever here.
        reset = (async () => (await resetSignInSecurity()).status)();
        await Promise.race([reset, realDelay(300)]);
        // The once-implementation is used up: this is the real one.
        return auth.createTokenPair(...args);
      });

    const res = await refresh(session.refresh_token);
    expect(hook).toHaveBeenCalled();
    expect(await reset).toBe(204);
    hook.mockRestore();

    // Whichever went first, nothing from before or during the reset works.
    if (res.status === 200) {
      const fresh = bodyOf<TokenPair>(res);
      await me(fresh.access_token).expect(401);
      await refresh(fresh.refresh_token).expect(401);
    } else {
      expect(res.status).toBe(401);
    }
    await me(session.access_token).expect(401);
    await refresh(session.refresh_token).expect(401);
    expect(
      await ctx.prisma.refreshToken.count({ where: { userId: user.id } }),
    ).toBe(0);
  });

  it('keeps access tokens from before the update working', async () => {
    const legacy = ctx
      .get(JwtService)
      .sign({ email: user.email, sub: user.id });

    await me(legacy).expect(200);
    await resetSignInSecurity().expect(204);
    await me(legacy).expect(401);
  });
});

describe('provider-only sign-in', () => {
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
    user = await ctx.registerUser();
  });

  const setOidc = (settings: Record<string, string>) =>
    ctx.prisma.settings.createMany({
      data: Object.entries(settings).map(([key, value]) => ({ key, value })),
    });

  const providerOnly = {
    oidc_enabled: 'true',
    oidc_provider_name: 'Pocket ID',
    oidc_issuer_url: 'https://auth.e2e.test',
    oidc_client_id: 'anchor',
    oidc_disable_internal_auth: 'true',
  };

  const login = () =>
    request(ctx.http)
      .post('/api/auth/login')
      .send({ email: user.email, password: 'password-123' });

  it('refuses email and password sign-in and sign-up', async () => {
    await setOidc(providerOnly);

    const signIn = await login().expect(403);
    expect(bodyOf<{ message: string }>(signIn).message).toBe(
      'Email and password sign-in is turned off. Sign in with Pocket ID.',
    );
    // The apps translate by code and fill in the provider themselves.
    expect(signIn.body).toMatchObject({
      code: 'PASSWORD_SIGN_IN_DISABLED',
      params: { provider: 'Pocket ID' },
    });
    await request(ctx.http)
      .post('/api/auth/register')
      .send({ email: 'new@e2e.test', password: 'password-123', name: 'New' })
      .expect(403);
    expect(await ctx.prisma.user.count()).toBe(1);

    const config = await request(ctx.http)
      .get('/api/auth/oidc/config')
      .expect(200);
    expect(bodyOf<{ disableInternalAuth: boolean }>(config)).toMatchObject({
      enabled: true,
      disableInternalAuth: true,
    });
  });

  it('gives the phone app its own client once an admin sets one', async () => {
    await setOidc(providerOnly);
    await ctx.prisma.user.update({
      where: { id: user.id },
      data: { isAdmin: true },
    });
    const phoneClient = async () =>
      bodyOf<{ clientId: string }>(
        await request(ctx.http).get('/api/auth/oidc/config').expect(200),
      ).clientId;

    expect(await phoneClient()).toBe('anchor');

    const saved = await user.http
      .patch('/api/admin/settings/oidc')
      .send({ mobileClientId: 'anchor-phone' })
      .expect(200);
    expect(
      bodyOf<{ clientId: string; mobileClientId: string }>(saved),
    ).toMatchObject({ clientId: 'anchor', mobileClientId: 'anchor-phone' });
    expect(await phoneClient()).toBe('anchor-phone');

    await user.http
      .patch('/api/admin/settings/oidc')
      .send({ mobileClientId: '' })
      .expect(200);
    expect(await phoneClient()).toBe('anchor');
  });

  it('keeps sessions that are already signed in', async () => {
    await setOidc(providerOnly);

    await user.http.get('/api/auth/me').expect(200);
  });

  it('shows a sign-in button for each provider an admin adds', async () => {
    await setOidc({ ...providerOnly, oidc_disable_internal_auth: 'false' });
    await ctx.prisma.user.update({
      where: { id: user.id },
      data: { isAdmin: true },
    });

    const added = await user.http
      .post('/api/admin/settings/oidc/providers')
      .send({
        id: 'work',
        name: 'Work Keycloak',
        issuerUrl: 'https://sso.e2e.test/realms/staff',
        clientId: 'anchor-plus',
        clientSecret: 'shh',
      })
      .expect(201);
    const [work] = bodyOf<{
      providers: {
        id: string;
        hasClientSecret: boolean;
        callbackUrl: string;
      }[];
    }>(added).providers;
    expect(work).toMatchObject({ id: 'work', hasClientSecret: true });
    expect(work.callbackUrl).toMatch(/\/api\/auth\/oidc\/callback\/work$/);
    await user.http
      .post('/api/admin/settings/oidc/providers')
      .send({
        id: 'work',
        issuerUrl: 'https://x.e2e.test',
        clientId: 'x',
      })
      .expect(409);

    const config = bodyOf<{
      providers: { id: string; name: string; clientId: string }[];
    }>(await request(ctx.http).get('/api/auth/oidc/config').expect(200));
    expect(config).toMatchObject({ enabled: true, providerName: 'Pocket ID' });
    expect(config.providers).toEqual([
      expect.objectContaining({ id: 'default', name: 'Pocket ID' }),
      expect.objectContaining({ id: 'work', clientId: 'anchor-plus' }),
    ]);
    // No secret reaches the sign-in page.
    expect(JSON.stringify(config)).not.toContain('shh');

    await request(ctx.http)
      .get('/api/auth/oidc/initiate?provider=nope')
      .expect(400);

    await user.http
      .patch('/api/admin/settings/oidc/providers/work')
      .send({ enabled: false })
      .expect(200);
    await user.http
      .delete('/api/admin/settings/oidc/providers/default')
      .expect(403);
    await user.http
      .delete('/api/admin/settings/oidc/providers/work')
      .expect(200);
    const after = bodyOf<{ providers: { id: string }[] }>(
      await request(ctx.http).get('/api/auth/oidc/config').expect(200),
    );
    expect(after.providers.map((p) => p.id)).toEqual(['default']);
  });

  it('keeps password sign-in while the provider is not set up', async () => {
    await setOidc({ ...providerOnly, oidc_issuer_url: '' });

    await login().expect(200);
    const config = await request(ctx.http)
      .get('/api/auth/oidc/config')
      .expect(200);
    expect(bodyOf<{ disableInternalAuth: boolean }>(config)).toMatchObject({
      enabled: false,
      disableInternalAuth: false,
    });
  });
});

describe('sign-up on a fresh server', () => {
  let ctx: E2EApp;

  beforeAll(async () => {
    ctx = await createE2EApp();
  });

  afterAll(async () => {
    await ctx.close();
  });

  beforeEach(async () => {
    await ctx.resetDb();
    // Nothing chosen yet, as on a new install.
    await ctx.prisma.settings.deleteMany({ where: { key: 'user_signup' } });
  });

  const register = (email: string) =>
    request(ctx.http)
      .post('/api/auth/register')
      .send({ email, password: 'password-123', name: 'Someone' })
      .expect(201);

  it('lets the first account in as an active admin, then asks for approval', async () => {
    const mode = await request(ctx.http)
      .get('/api/auth/registration-mode')
      .expect(200);
    expect(bodyOf<{ mode: string }>(mode).mode).toBe('enabled');

    const admin = bodyOf<{
      access_token?: string;
      user: { isAdmin: boolean; status: string };
    }>(await register('admin@e2e.test'));
    expect(admin.user).toMatchObject({ isAdmin: true, status: 'active' });
    expect(admin.access_token).toBeTruthy();

    const next = bodyOf<{ access_token?: string; user: { status: string } }>(
      await register('next@e2e.test'),
    );
    expect(next.user.status).toBe('pending');
    expect(next.access_token).toBeUndefined();
  });
});
