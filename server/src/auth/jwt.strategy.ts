import { ExtractJwt, Strategy } from 'passport-jwt';
import { PassportStrategy } from '@nestjs/passport';
import { Inject, Injectable, UnauthorizedException } from '@nestjs/common';
import type { ConfigType } from '@nestjs/config';
import { PrismaService } from 'src/prisma/prisma.service';
import { AuthConfig } from '../config/configuration';
import { coded, ErrorCode } from '../common/errors/coded';
import { isSessionEnded } from './utils/session-lock';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(
    @Inject(AuthConfig.KEY)
    authConfig: ConfigType<typeof AuthConfig>,
    private prisma: PrismaService,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: authConfig.jwtSecret,
    });
  }

  async validate(payload: { sub: string; sv?: unknown }) {
    const row = await this.prisma.user.findUnique({
      where: { id: payload.sub },
      select: {
        id: true,
        email: true,
        name: true,
        profileImage: true,
        isAdmin: true,
        status: true,
        createdAt: true,
        updatedAt: true,
        sessionVersion: true,
      },
    });

    if (!row) {
      throw coded(
        new UnauthorizedException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }
    const { sessionVersion, ...user } = row;

    // Signed out everywhere since this token was handed out.
    if (isSessionEnded(payload.sv, sessionVersion)) {
      throw coded(
        new UnauthorizedException('Session ended'),
        ErrorCode.TOKEN_INVALID,
      );
    }

    // Reject pending users
    if (user.status === 'pending') {
      throw coded(
        new UnauthorizedException('Account pending approval'),
        ErrorCode.ACCOUNT_PENDING,
      );
    }

    return user;
  }
}
