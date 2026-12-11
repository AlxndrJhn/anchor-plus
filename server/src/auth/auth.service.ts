import {
  Inject,
  Injectable,
  UnauthorizedException,
  ConflictException,
  BadRequestException,
  ForbiddenException,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import type { ConfigType } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import { SettingsService } from '../settings/settings.service';
import { OidcConfigService } from './oidc/oidc-config.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UserStatus } from '../generated/prisma/enums';
import type { Prisma } from '../generated/prisma/client';
import * as bcrypt from 'bcrypt';
import * as crypto from 'crypto';
import * as fs from 'fs/promises';
import * as path from 'path';
import { generateApiToken } from './utils/generate-api-token';
import { END_ACCESS_TOKENS, lockUser } from './utils/session-lock';
import { TwoStepService } from './two-step.service';
import { SecondFactorService } from './second-factor.service';
import {
  PROFILE_IMAGE_EXTENSIONS,
  storedProfileImageFile,
} from './utils/profile-image.util';
import { deleteFileIfExists } from '../common/utils/file-system.util';
import { normalizeEmail, sameEmail } from '../common/utils/email.util';
import { AttemptLimiter } from '../common/utils/attempt-limiter';
import { StorageConfig } from '../config/configuration';
import { PUBLIC_PROFILES_PREFIX } from '../config/storage.constants';
import {
  API_TOKEN_MAX_GENERATION_RETRIES,
  BCRYPT_SALT_ROUNDS,
  FAILED_GUESS_WINDOW_MS,
  MAX_FAILED_GUESSES,
  REFRESH_TOKEN_BYTES,
  REFRESH_TOKEN_REUSE_WINDOW_MS,
  REFRESH_TOKEN_VALIDITY_DAYS,
} from './constants/auth.constants';
import { currentUserAgent } from '../common/utils/request-context';
import { describeDevice, trimUserAgent } from './utils/device-label.util';
import { coded, ErrorCode } from '../common/errors/coded';
import { UserDeletionService } from '../users/user-deletion.service';
import type { ProviderSession } from './oidc/oidc.types';

/** What a refresh carries on from the token before it. */
interface CarriedSession {
  sessionId: string;
  signedInAt: Date;
  userAgent: string | null;
  oidcProviderId?: string | null;
  providerSid?: string | null;
  providerIdToken?: string | null;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);
  private readonly failedLogins = new AttemptLimiter(
    MAX_FAILED_GUESSES,
    FAILED_GUESS_WINDOW_MS,
  );

  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
    private settingsService: SettingsService,
    private oidcConfigService: OidcConfigService,
    private twoStepService: TwoStepService,
    private secondFactorService: SecondFactorService,
    @Inject(StorageConfig.KEY)
    private storageConfig: ConfigType<typeof StorageConfig>,
    private userDeletion: UserDeletionService,
  ) {}

  /** Sign-up is open to the very first account, which becomes the admin. */
  async getRegistrationMode() {
    if ((await this.prisma.user.count()) === 0) return { mode: 'enabled' };
    return {
      mode: await this.settingsService.getRegistrationMode(),
    };
  }

  async register(registerDto: RegisterDto) {
    const oidc = await this.oidcConfigService.getPublicConfig();
    if (oidc.disableInternalAuth) {
      throw coded(
        new ForbiddenException(
          `Email and password sign-up is turned off. Sign up with ${oidc.providerName}.`,
        ),
        ErrorCode.PASSWORD_SIGN_UP_DISABLED,
        { provider: oidc.providerName },
      );
    }

    const registrationMode = await this.settingsService.getRegistrationMode();
    // Let in the very first account, the admin's, whatever the mode: there's
    // no one yet to approve it.
    const isFirstUser = (await this.prisma.user.count()) === 0;

    if (registrationMode === 'disabled' && !isFirstUser) {
      throw coded(
        new ForbiddenException('Registration is disabled'),
        ErrorCode.REGISTRATION_DISABLED,
      );
    }

    const existingUser = await this.prisma.user.findFirst({
      where: { email: sameEmail(registerDto.email) },
    });

    if (existingUser) {
      throw coded(
        new ConflictException('User already exists'),
        ErrorCode.USER_EXISTS,
      );
    }

    const hashedPassword = await bcrypt.hash(
      registerDto.password,
      BCRYPT_SALT_ROUNDS,
    );

    // Check if this is the first user (no admins exist)
    const adminCount = await this.prisma.user.count({
      where: { isAdmin: true },
    });

    // Determine user status based on registration mode
    const userStatus =
      registrationMode === 'review' && !isFirstUser
        ? UserStatus.pending
        : UserStatus.active;

    const user = await this.prisma.user.create({
      data: {
        email: normalizeEmail(registerDto.email),
        password: hashedPassword,
        name: registerDto.name,
        isAdmin: adminCount === 0, // First user becomes admin
        status: userStatus,
      },
      select: {
        id: true,
        email: true,
        name: true,
        profileImage: true,
        isAdmin: true,
        status: true,
        createdAt: true,
        updatedAt: true,
      },
    });

    // Only return token if user is active (not pending)
    if (user.status === UserStatus.active) {
      const tokens = await this.createTokenPair(user.id, user.email);
      return {
        ...tokens,
        user,
      };
    }

    // Return without token for pending users
    return {
      user,
      message: 'Registration successful. Your account is pending approval.',
    };
  }

  async login(loginDto: LoginDto) {
    const oidc = await this.oidcConfigService.getPublicConfig();
    if (oidc.disableInternalAuth) {
      throw coded(
        new ForbiddenException(
          `Email and password sign-in is turned off. Sign in with ${oidc.providerName}.`,
        ),
        ErrorCode.PASSWORD_SIGN_IN_DISABLED,
        { provider: oidc.providerName },
      );
    }

    const attemptKey = normalizeEmail(loginDto.email);
    this.failedLogins.check(attemptKey);

    // Accounts made before emails were matched without case may differ in
    // case only; the one typed exactly comes first.
    const candidates = await this.prisma.user.findMany({
      where: { email: sameEmail(loginDto.email) },
      select: {
        id: true,
        email: true,
        password: true,
        name: true,
        profileImage: true,
        isAdmin: true,
        status: true,
        passwordSignIn: true,
        createdAt: true,
        updatedAt: true,
      },
    });
    candidates.sort(
      (a, b) =>
        Number(b.email === loginDto.email) - Number(a.email === loginDto.email),
    );

    if (candidates.length === 0) {
      this.failedLogins.fail(attemptKey);
      throw coded(
        new UnauthorizedException('Invalid credentials'),
        ErrorCode.INVALID_CREDENTIALS,
      );
    }

    // OIDC users don't have passwords - they must use OIDC login
    if (candidates.every((candidate) => !candidate.password)) {
      throw coded(
        new UnauthorizedException(
          'This account uses OIDC authentication. Please use the OIDC login option.',
        ),
        ErrorCode.OIDC_ACCOUNT,
      );
    }

    let user: (typeof candidates)[number] | undefined;
    for (const candidate of candidates) {
      if (
        candidate.password &&
        (await bcrypt.compare(loginDto.password, candidate.password))
      ) {
        user = candidate;
        break;
      }
    }

    if (!user) {
      this.failedLogins.fail(attemptKey);
      throw coded(
        new UnauthorizedException('Invalid credentials'),
        ErrorCode.INVALID_CREDENTIALS,
      );
    }
    this.failedLogins.succeed(attemptKey);

    // Check if user is pending approval
    if (user.status === UserStatus.pending) {
      throw coded(
        new ForbiddenException(
          'Account pending approval. Please wait for an administrator to approve your account.',
        ),
        ErrorCode.ACCOUNT_PENDING,
      );
    }

    // Told only to whoever knows the password.
    if (!user.passwordSignIn) {
      throw coded(
        new ForbiddenException(
          'Password sign-in is turned off for this account. Sign in with a passkey.',
        ),
        ErrorCode.PASSKEY_ONLY,
      );
    }
    await this.twoStepService.checkSignIn(user.id, loginDto.code);
    await this.secondFactorService.checkPasswordSignIn(user.id);

    // Remove password from user object
    const { password, passwordSignIn, ...userWithoutPassword } = user;

    const tokens = await this.createTokenPair(user.id, user.email);
    return {
      ...tokens,
      user: {
        ...userWithoutPassword,
        hasPassword: true,
        secondFactor: await this.secondFactorService.getStatus(user.id),
      },
    };
  }

  async getMe<T extends { id: string }>(user: T) {
    const row = await this.prisma.user.findUnique({
      where: { id: user.id },
      select: { password: true },
    });
    return {
      ...user,
      hasPassword: !!row?.password,
      secondFactor: await this.secondFactorService.getStatus(user.id),
    };
  }

  /** How this person signs in, for Settings. */
  async getSecurity(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        password: true,
        passwordSignIn: true,
        totpSecret: true,
        totpRecoveryCodes: true,
        oidcIdentities: { select: { issuer: true } },
        passkeys: {
          select: { id: true, name: true, createdAt: true, lastUsedAt: true },
          orderBy: { createdAt: 'asc' },
        },
      },
    });
    if (!user)
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    return {
      hasPassword: !!user.password,
      passwordSignIn: user.passwordSignIn,
      twoStep: !!user.totpSecret,
      recoveryCodesLeft: user.totpRecoveryCodes.length,
      providerLinked: user.oidcIdentities.length > 0,
      /** The sign-in providers this account is connected to, by ID. */
      linkedProviders: await this.oidcConfigService.getProviderIdsForIssuers(
        user.oidcIdentities.map((link) => link.issuer),
      ),
      passkeys: user.passkeys,
      secondFactor: await this.secondFactorService.getStatus(userId),
    };
  }

  /** Off only while a passkey can still sign this person in. */
  async setPasswordSignIn(userId: string, enabled: boolean) {
    if (!enabled) {
      const passkeys = await this.prisma.passkey.count({ where: { userId } });
      if (passkeys === 0)
        throw coded(
          new BadRequestException(
            'Add a passkey before turning password sign-in off',
          ),
          ErrorCode.PASSKEY_NEEDED,
        );
    }
    await this.prisma.user.update({
      where: { id: userId },
      data: { passwordSignIn: enabled },
    });
    return this.getSecurity(userId);
  }

  async refreshTokens(
    refreshToken: string,
  ): Promise<{ access_token: string; refresh_token: string }> {
    const invalid = () =>
      coded(
        new UnauthorizedException('Invalid refresh token'),
        ErrorCode.REFRESH_TOKEN_INVALID,
      );
    const owner = await this.prisma.refreshToken.findUnique({
      where: { token: refreshToken },
      select: { userId: true },
    });
    if (!owner) throw invalid();

    // Under the user row's lock, which signing out also takes: either this
    // refresh finishes first and the sign-out takes back what it handed out,
    // or the sign-out goes first and the token is gone when read again here.
    const result = await this.prisma.$transaction(async (tx) => {
      await lockUser(tx, owner.userId);
      const storedToken = await tx.refreshToken.findUnique({
        where: { token: refreshToken },
        include: { user: true },
      });
      if (!storedToken) throw invalid();

      if (storedToken.expiresAt < new Date()) {
        return { expired: storedToken.id };
      }

      // Check if user is still active
      if (storedToken.user.status === UserStatus.pending) {
        throw coded(
          new UnauthorizedException('Account pending approval'),
          ErrorCode.ACCOUNT_PENDING,
        );
      }

      const tokens = await this.createTokenPair(
        storedToken.user.id,
        storedToken.user.email,
        storedToken,
        tx,
      );

      // Keep the old token working for the reuse window.
      const reuseUntil = new Date(Date.now() + REFRESH_TOKEN_REUSE_WINDOW_MS);
      await tx.refreshToken.updateMany({
        where: { id: storedToken.id, expiresAt: { gt: reuseUntil } },
        data: { expiresAt: reuseUntil },
      });
      return { tokens };
    });

    if (result.tokens) return result.tokens;
    // deleteMany: a concurrent refresh may have already consumed the row.
    await this.prisma.refreshToken.deleteMany({
      where: { id: result.expired },
    });
    throw coded(
      new UnauthorizedException('Refresh token has expired'),
      ErrorCode.REFRESH_TOKEN_EXPIRED,
    );
  }

  /**
   * Signs this device out: ends the session the token belongs to, with the
   * tokens a refresh left behind. Returns the provider sign-in the session
   * began with, if any, so the app can sign out there too; says nothing
   * about whether the token existed.
   */
  async revokeRefreshToken(
    refreshToken?: string,
  ): Promise<ProviderSession | undefined> {
    if (!refreshToken) return undefined;
    try {
      const stored = await this.prisma.refreshToken.findUnique({
        where: { token: refreshToken },
        select: {
          userId: true,
          sessionId: true,
          oidcProviderId: true,
          providerSid: true,
          providerIdToken: true,
        },
      });
      if (!stored) return undefined;
      await this.prisma.refreshToken.deleteMany({
        where: { userId: stored.userId, sessionId: stored.sessionId },
      });
      if (!stored.oidcProviderId) return undefined;
      return {
        providerId: stored.oidcProviderId,
        ...(stored.providerSid ? { sid: stored.providerSid } : {}),
        ...(stored.providerIdToken ? { idToken: stored.providerIdToken } : {}),
      };
    } catch {
      // Silently ignore - don't leak whether token existed
      return undefined;
    }
  }

  /**
   * Ends the sessions a provider's back-channel logout names: those of its
   * session ID ([sid]), or, naming only the person, every session they began
   * with that provider. Their access tokens stop working at once; the
   * person's other devices get new ones with their refresh tokens. Returns
   * the people whose sessions ended.
   */
  async endProviderSessions(signOut: {
    providerId: string;
    sid?: string;
    userId?: string;
  }): Promise<string[]> {
    if (!signOut.sid && !signOut.userId) return [];
    const where: Prisma.RefreshTokenWhereInput = {
      oidcProviderId: signOut.providerId,
      ...(signOut.sid ? { providerSid: signOut.sid } : {}),
      ...(signOut.userId ? { userId: signOut.userId } : {}),
    };
    const owners = await this.prisma.refreshToken.findMany({
      where,
      select: { userId: true },
      distinct: ['userId'],
    });
    for (const { userId } of owners) {
      // The user update goes first, so it holds the lock a refresh takes.
      await this.prisma.$transaction([
        this.prisma.user.update({
          where: { id: userId },
          data: END_ACCESS_TOKENS,
        }),
        this.prisma.refreshToken.deleteMany({ where: { ...where, userId } }),
      ]);
    }
    return owners.map((owner) => owner.userId);
  }

  /**
   * Signs out every device but [keepRefreshToken]'s, or all without one.
   * With [endAccessTokens] the access tokens already handed out stop working
   * too; the kept device then gets a new one with its refresh token.
   */
  async revokeOtherRefreshTokens(
    userId: string,
    keepRefreshToken?: string,
    { endAccessTokens = false } = {},
  ): Promise<void> {
    const kept = keepRefreshToken
      ? await this.prisma.refreshToken.findUnique({
          where: { token: keepRefreshToken },
        })
      : null;
    await this.prisma.$transaction([
      // First, so it holds the lock a refresh takes (see refreshTokens).
      endAccessTokens
        ? this.prisma.user.update({
            where: { id: userId },
            data: END_ACCESS_TOKENS,
          })
        : lockUser(this.prisma, userId),
      this.prisma.refreshToken.deleteMany({
        where: !keepRefreshToken
          ? { userId }
          : kept?.userId === userId
            ? { userId, sessionId: { not: kept.sessionId } }
            : { userId, token: { not: keepRefreshToken } },
      }),
    ]);
  }

  /** The devices signed in as this person, the one asking first. */
  async listSessions(userId: string, currentRefreshToken?: string) {
    const tokens = await this.prisma.refreshToken.findMany({
      where: { userId, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });
    const currentSessionId = tokens.find(
      (t) => currentRefreshToken && t.token === currentRefreshToken,
    )?.sessionId;
    // Newest first, so a session's first token is its latest refresh.
    const sessions = new Map<string, (typeof tokens)[number]>();
    for (const token of tokens) {
      if (!sessions.has(token.sessionId)) sessions.set(token.sessionId, token);
    }
    return [...sessions.values()]
      .map((t) => ({
        id: t.sessionId,
        device: describeDevice(t.userAgent),
        signedInAt: t.signedInAt,
        lastActiveAt: t.createdAt,
        current: t.sessionId === currentSessionId,
      }))
      .sort((a, b) => Number(b.current) - Number(a.current));
  }

  async revokeSession(userId: string, sessionId: string): Promise<void> {
    // Under the lock a refresh takes, so the session can't refresh past this.
    const [, { count }] = await this.prisma.$transaction([
      lockUser(this.prisma, userId),
      this.prisma.refreshToken.deleteMany({ where: { userId, sessionId } }),
    ]);
    if (count === 0)
      throw coded(
        new NotFoundException('Session not found'),
        ErrorCode.SESSION_NOT_FOUND,
      );
  }

  async getApiToken(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, status: true, apiToken: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    if (user.status !== UserStatus.active) {
      throw coded(
        new ForbiddenException('Account pending approval'),
        ErrorCode.ACCOUNT_PENDING,
      );
    }

    return { apiToken: user.apiToken };
  }

  async revokeApiToken(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, status: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    if (user.status !== UserStatus.active) {
      throw coded(
        new ForbiddenException('Account pending approval'),
        ErrorCode.ACCOUNT_PENDING,
      );
    }

    await this.prisma.user.update({
      where: { id: userId },
      data: { apiToken: null },
    });

    return { apiToken: null };
  }

  async regenerateApiToken(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, status: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    if (user.status !== UserStatus.active) {
      throw coded(
        new ForbiddenException('Account pending approval'),
        ErrorCode.ACCOUNT_PENDING,
      );
    }

    const apiToken = await this.generateUniqueApiToken();
    await this.prisma.user.update({
      where: { id: userId },
      data: { apiToken },
    });

    return { apiToken };
  }

  async changePassword(userId: string, changePasswordDto: ChangePasswordDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, password: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    // OIDC users don't have passwords
    if (!user.password) {
      throw coded(
        new BadRequestException(
          'Password change is not available for OIDC-authenticated users. Please change your password through your identity provider.',
        ),
        ErrorCode.PASSWORD_CHANGE_UNAVAILABLE,
      );
    }

    // Verify current password
    this.failedLogins.check(`user:${userId}`);
    const isCurrentPasswordValid = await bcrypt.compare(
      changePasswordDto.currentPassword,
      user.password,
    );

    if (!isCurrentPasswordValid) {
      this.failedLogins.fail(`user:${userId}`);
      throw coded(
        new ForbiddenException('Current password is incorrect'),
        ErrorCode.CURRENT_PASSWORD_INCORRECT,
      );
    }
    this.failedLogins.succeed(`user:${userId}`);

    // Check if new password is different from current password
    const isSamePassword = await bcrypt.compare(
      changePasswordDto.newPassword,
      user.password,
    );

    if (isSamePassword) {
      throw coded(
        new BadRequestException(
          'New password must be different from current password',
        ),
        ErrorCode.PASSWORD_UNCHANGED,
      );
    }

    // Hash and update password
    const hashedPassword = await bcrypt.hash(
      changePasswordDto.newPassword,
      BCRYPT_SALT_ROUNDS,
    );

    // Whoever knew the old password is signed out everywhere else. The user
    // update goes first, so it holds the lock a refresh takes.
    await this.prisma.$transaction([
      this.prisma.user.update({
        where: { id: userId },
        data: { password: hashedPassword },
      }),
      this.prisma.refreshToken.deleteMany({
        where: {
          userId,
          ...(changePasswordDto.refreshToken
            ? { token: { not: changePasswordDto.refreshToken } }
            : {}),
        },
      }),
    ]);

    return { message: 'Password changed successfully' };
  }

  /**
   * Before a change a stolen session must not make on its own: an account
   * with a password has to give it (403 CURRENT_PASSWORD_INCORRECT when it's
   * wrong or missing); one that signs in only with a provider or a passkey has
   * none to ask for and passes.
   */
  async confirmPassword(userId: string, password?: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { password: true, isAdmin: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    if (user.password) {
      this.failedLogins.check(`user:${userId}`);
      const isPasswordValid =
        !!password && (await bcrypt.compare(password, user.password));
      if (!isPasswordValid) {
        this.failedLogins.fail(`user:${userId}`);
        throw coded(
          new ForbiddenException('Current password is incorrect'),
          ErrorCode.CURRENT_PASSWORD_INCORRECT,
        );
      }
      this.failedLogins.succeed(`user:${userId}`);
    }

    return user;
  }

  /**
   * Deletes the person's own account and everything in it. An account with a
   * password asks for it; one from a sign-in provider has none to ask for. The only admin can't leave while
   * other people still use the server, or no one could run it.
   */
  async deleteAccount(userId: string, password?: string) {
    const user = await this.confirmPassword(userId, password);

    if (user.isAdmin) {
      const [adminCount, userCount] = await Promise.all([
        this.prisma.user.count({ where: { isAdmin: true } }),
        this.prisma.user.count(),
      ]);
      if (adminCount === 1 && userCount > 1) {
        throw coded(
          new ConflictException(
            'Make someone else an admin before deleting this account',
          ),
          ErrorCode.LAST_ADMIN,
        );
      }
    }

    await this.userDeletion.deleteUser(userId);

    return { message: 'Account deleted' };
  }

  async updateProfile(userId: string, updateProfileDto: UpdateProfileDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    try {
      const updatedUser = await this.prisma.user.update({
        where: { id: userId },
        data: { name: updateProfileDto.name },
        select: {
          id: true,
          email: true,
          name: true,
          profileImage: true,
          isAdmin: true,
          status: true,
          createdAt: true,
          updatedAt: true,
        },
      });

      return updatedUser;
    } catch {
      throw coded(
        new BadRequestException('Failed to update profile. Please try again.'),
        ErrorCode.PROFILE_UPDATE_FAILED,
      );
    }
  }

  async uploadProfileImage(userId: string, file: Express.Multer.File) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, profileImage: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    const uploadsDir = this.storageConfig.profilesDir;
    await fs.mkdir(uploadsDir, { recursive: true });

    // File validation is handled at controller level with ParseFilePipe.
    // The extension comes from the checked type, never the uploaded name, so
    // the file is always served as an image.
    const ext = PROFILE_IMAGE_EXTENSIONS[file.mimetype];
    if (!ext) {
      throw coded(
        new BadRequestException('Profile image must be JPEG, PNG or WebP'),
        ErrorCode.PROFILE_IMAGE_TYPE,
      );
    }
    const timestamp = Date.now();
    const filename = `${userId}-${timestamp}${ext}`;
    const filePath = path.join(uploadsDir, filename);
    const imagePath = `${PUBLIC_PROFILES_PREFIX}/${filename}`;

    const oldImagePath: string | null = user.profileImage || null;
    let fileSaved = false;

    try {
      // Save new file first
      await fs.writeFile(filePath, file.buffer);
      fileSaved = true;

      // Update database with new image path
      const updatedUser = await this.prisma.user.update({
        where: { id: userId },
        data: { profileImage: imagePath },
        select: {
          id: true,
          email: true,
          name: true,
          profileImage: true,
          isAdmin: true,
          status: true,
          createdAt: true,
          updatedAt: true,
        },
      });

      // Delete old image only after successful database update
      if (oldImagePath && oldImagePath !== imagePath) {
        await this.deleteProfileImage(oldImagePath);
      }

      return updatedUser;
    } catch {
      // If database update fails, delete the newly uploaded file
      if (fileSaved) {
        await deleteFileIfExists(filePath, this.logger);
      }
      throw coded(
        new BadRequestException(
          'Failed to upload profile image. Please try again.',
        ),
        ErrorCode.PROFILE_IMAGE_UPLOAD_FAILED,
      );
    }
  }

  async removeProfileImage(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, profileImage: true },
    });

    if (!user) {
      throw coded(
        new ForbiddenException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    const oldImagePath: string | null = user.profileImage || null;

    try {
      const updatedUser = await this.prisma.user.update({
        where: { id: userId },
        data: { profileImage: null },
        select: {
          id: true,
          email: true,
          name: true,
          profileImage: true,
          isAdmin: true,
          status: true,
          createdAt: true,
          updatedAt: true,
        },
      });

      // Delete old image only after successful database update
      if (oldImagePath) {
        await this.deleteProfileImage(oldImagePath);
      }

      return updatedUser;
    } catch {
      throw coded(
        new BadRequestException(
          'Failed to remove profile image. Please try again.',
        ),
        ErrorCode.PROFILE_IMAGE_REMOVE_FAILED,
      );
    }
  }

  private async deleteProfileImage(profileImagePath: string): Promise<void> {
    const fullPath = storedProfileImageFile(
      this.storageConfig.profilesDir,
      profileImagePath,
    );
    if (!fullPath) return;
    await deleteFileIfExists(fullPath, this.logger);
  }

  // Generate a secure random refresh token
  private generateRefreshTokenString(): string {
    return crypto.randomBytes(REFRESH_TOKEN_BYTES).toString('hex');
  }

  private async generateUniqueApiToken(): Promise<string> {
    // Retry a few times to avoid edge-case collisions on the unique column.
    for (let i = 0; i < API_TOKEN_MAX_GENERATION_RETRIES; i++) {
      const candidate = generateApiToken();
      const existingUser = await this.prisma.user.findUnique({
        where: { apiToken: candidate },
        select: { id: true },
      });

      if (!existingUser) {
        return candidate;
      }
    }

    throw coded(
      new BadRequestException(
        'Failed to generate API token. Please try again.',
      ),
      ErrorCode.API_TOKEN_FAILED,
    );
  }

  /**
   * Signs a device in, or carries [session] on to its next token. Runs under
   * the user row's lock (see refreshTokens), inside [tx] when given. A new
   * session that began with a sign-in provider keeps [provider] with it.
   */
  async createTokenPair(
    userId: string,
    email: string,
    session?: CarriedSession,
    tx?: Prisma.TransactionClient,
    provider?: ProviderSession,
  ): Promise<{ access_token: string; refresh_token: string }> {
    if (!tx) {
      return this.prisma.$transaction((inner) =>
        this.createTokenPair(userId, email, session, inner, provider),
      );
    }
    const [row] = await lockUser(tx, userId);
    if (!row) {
      throw coded(
        new UnauthorizedException('User not found'),
        ErrorCode.USER_NOT_FOUND,
      );
    }

    // Generate access token (short-lived), tied to the session version.
    const accessToken = this.jwtService.sign({
      email,
      sub: userId,
      sv: row.sessionVersion,
    });

    // Generate refresh token (long-lived)
    const refreshTokenString = this.generateRefreshTokenString();
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + REFRESH_TOKEN_VALIDITY_DAYS);

    // Store refresh token in database
    await tx.refreshToken.create({
      data: {
        token: refreshTokenString,
        userId,
        expiresAt,
        ...(session && {
          sessionId: session.sessionId,
          signedInAt: session.signedInAt,
          oidcProviderId: session.oidcProviderId ?? null,
          providerSid: session.providerSid ?? null,
          providerIdToken: session.providerIdToken ?? null,
        }),
        ...(!session &&
          provider && {
            oidcProviderId: provider.providerId,
            providerSid: provider.sid ?? null,
            providerIdToken: provider.idToken ?? null,
          }),
        userAgent: trimUserAgent(currentUserAgent()) ?? session?.userAgent,
      },
    });

    return {
      access_token: accessToken,
      refresh_token: refreshTokenString,
    };
  }
}
