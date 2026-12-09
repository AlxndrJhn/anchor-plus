import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { Actor, bodyOf, createE2EApp, E2EApp } from '../support';

const PASSWORD = 'password-123';

/** Starting authenticator-app setup from Settings needs the password. */
describe('two-step setup', () => {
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
    user = await ctx.registerUser('User');
  });

  const startSetup = (actor: Actor, body: object = {}) =>
    actor.http.post('/api/auth/two-step/setup').send(body);

  it('shows a QR code once the password is right', async () => {
    const res = await startSetup(user, { password: PASSWORD }).expect(200);

    const { secret, uri } = bodyOf<{ secret: string; uri: string }>(res);
    expect(secret).not.toBe('');
    expect(uri).toMatch(/^otpauth:\/\//);
  });

  it.each([
    ['a wrong password', { password: 'not-it' }],
    ['no password', {}],
  ])('refuses %s with 403', async (_, body) => {
    const res = await startSetup(user, body).expect(403);

    expect(bodyOf<{ code: string }>(res).code).toBe(
      'CURRENT_PASSWORD_INCORRECT',
    );
  });

  it('asks no password of an account that has none', async () => {
    await ctx.prisma.user.update({
      where: { id: user.id },
      data: { password: null },
    });

    await startSetup(user).expect(200);
  });
});
