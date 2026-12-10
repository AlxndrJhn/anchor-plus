import { describe, expect, it, vi } from 'vitest';
import { ForbiddenException } from '@nestjs/common';
import type { User } from 'src/generated/prisma/client';
import { SecurityController } from './security.controller';
import type { AuthService } from './auth.service';
import type { PasskeyService } from './passkey.service';
import type { TwoStepService } from './two-step.service';
import { coded, ErrorCode } from '../common/errors/coded';

function setup(passwordRight: boolean) {
  const authService = {
    confirmPassword: vi.fn(() =>
      passwordRight
        ? Promise.resolve({ password: 'hash', isAdmin: false })
        : Promise.reject(
            coded(
              new ForbiddenException('Current password is incorrect'),
              ErrorCode.CURRENT_PASSWORD_INCORRECT,
            ),
          ),
    ),
  };
  const twoStepService = {
    start: vi.fn().mockResolvedValue({ secret: 'S', uri: 'otpauth://x' }),
  };
  const controller = new SecurityController(
    authService as unknown as AuthService,
    {} as PasskeyService,
    twoStepService as unknown as TwoStepService,
  );
  return { controller, authService, twoStepService };
}

const user = { id: 'u1' } as User;

describe('SecurityController two-step setup', () => {
  it('starts the setup once the password is right', async () => {
    const { controller, authService, twoStepService } = setup(true);

    await expect(
      controller.startTwoStep(user, { password: 'correct horse' }),
    ).resolves.toEqual({ secret: 'S', uri: 'otpauth://x' });
    expect(authService.confirmPassword).toHaveBeenCalledWith(
      'u1',
      'correct horse',
    );
    expect(twoStepService.start).toHaveBeenCalledWith('u1');
  });

  it.each([['wrong'], [undefined]])(
    'answers 403 and starts nothing with the password %s',
    async (password) => {
      const { controller, twoStepService } = setup(false);

      await expect(
        controller.startTwoStep(user, { password }),
      ).rejects.toMatchObject({
        constructor: ForbiddenException,
        response: { code: 'CURRENT_PASSWORD_INCORRECT' },
      });
      expect(twoStepService.start).not.toHaveBeenCalled();
    },
  );
});
