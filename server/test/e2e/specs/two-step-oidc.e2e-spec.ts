import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import request from 'supertest';
import { OidcService } from 'src/auth/oidc/oidc.service';
import { totpCode } from 'src/auth/utils/totp';
import { Actor, bodyOf, createE2EApp, E2EApp } from '../support';

const STEP_MS = 30_000;
const currentStep = () => Math.floor(Date.now() / STEP_MS);

describe('two-step on a provider sign-in', () => {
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

  /** What the provider callback leaves behind: a one-time exchange code. */
  const providerSignIn = () =>
    ctx.get(OidcService).createExchangeCode({
      userId: user.id,
      redirectUrl: '/notes',
    });

  const exchange = (body: Record<string, string>) =>
    request(ctx.http).post('/api/auth/oidc/exchange').send(body);

  const turnOnTwoStep = async () => {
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
    return setup.secret;
  };

  it('signs an account without an authenticator app straight in', async () => {
    const code = providerSignIn();
    const res = await exchange({ code }).expect(201);
    expect(bodyOf<{ redirectUrl: string }>(res).redirectUrl).toBe('/notes');
    await exchange({ code }).expect(400);
  });

  it('asks for the authenticator code before any session exists', async () => {
    const secret = await turnOnTwoStep();
    const sessionsBefore = await ctx.prisma.refreshToken.count({
      where: { userId: user.id },
    });
    const code = providerSignIn();

    const missing = await exchange({ code }).expect(401);
    expect(bodyOf<{ code: string }>(missing).code).toBe('TWO_STEP_REQUIRED');
    const wrong = await exchange({ code, totp: '000000' }).expect(401);
    expect(bodyOf<{ code: string }>(wrong).code).toBe('TWO_STEP_CODE_WRONG');
    expect(
      await ctx.prisma.refreshToken.count({ where: { userId: user.id } }),
    ).toBe(sessionsBefore);

    // The step after the one that turned it on, within the allowed drift.
    const res = await exchange({
      code,
      totp: totpCode(secret, currentStep() + 1),
    }).expect(201);
    const { access_token } = bodyOf<{ access_token: string }>(res);
    await request(ctx.http)
      .get('/api/auth/me')
      .set('Authorization', `Bearer ${access_token}`)
      .expect(200);
    await exchange({ code }).expect(400);
  });
});
