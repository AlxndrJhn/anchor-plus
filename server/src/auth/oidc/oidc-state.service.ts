import { Injectable, Logger, OnModuleDestroy } from '@nestjs/common';
import type { OidcSignIn } from './oidc.types';
import { PRIMARY_OIDC_PROVIDER_ID } from './oidc-providers';

export interface OidcState {
  state: string;
  codeVerifier?: string;
  redirectUrl?: string;
  /** Set when a signed-in person connects their account to the provider. */
  linkUserId?: string;
  /** The provider the sign-in went to; its callback must be the one used. */
  providerId: string;
  expiresAt: number;
}

export type { OidcSignIn };

/**
 * In-memory store for OIDC state and exchange codes.
 */
@Injectable()
export class OidcStateService implements OnModuleDestroy {
  private readonly logger = new Logger(OidcStateService.name);
  private readonly stateStore = new Map<string, OidcState>();
  private readonly exchangeCodeStore = new Map<
    string,
    { signIn: OidcSignIn; expiresAt: number; held: boolean }
  >();
  private readonly STATE_EXPIRY_MS = 10 * 60 * 1000; // 10 minutes
  private readonly EXCHANGE_CODE_EXPIRY_MS = 60 * 1000; // 1 minute
  // Time to open the authenticator app and type its code.
  private readonly CODE_ENTRY_EXPIRY_MS = 5 * 60 * 1000; // 5 minutes
  private cleanupInterval: NodeJS.Timeout | null = null;

  constructor() {
    // Start cleanup interval
    this.startCleanupInterval();
  }

  /**
   * Store OIDC state for CSRF protection
   */
  storeState(
    state: string,
    codeVerifier?: string,
    redirectUrl?: string,
    linkUserId?: string,
    providerId: string = PRIMARY_OIDC_PROVIDER_ID,
  ): void {
    this.stateStore.set(state, {
      state,
      codeVerifier,
      redirectUrl,
      linkUserId,
      providerId,
      expiresAt: Date.now() + this.STATE_EXPIRY_MS,
    });
  }

  /**
   * Retrieve and validate OIDC state
   */
  getState(state: string): OidcState | null {
    const storedState = this.stateStore.get(state);
    if (!storedState) {
      return null;
    }

    // Check if expired
    if (Date.now() > storedState.expiresAt) {
      this.stateStore.delete(state);
      return null;
    }

    return storedState;
  }

  /**
   * Remove state after use
   */
  deleteState(state: string): void {
    this.stateStore.delete(state);
  }

  /**
   * Store a provider sign-in under a one-time exchange code (short-lived,
   * single-use).
   */
  storeExchangeResult(code: string, signIn: OidcSignIn): void {
    this.exchangeCodeStore.set(code, {
      signIn,
      expiresAt: Date.now() + this.EXCHANGE_CODE_EXPIRY_MS,
      held: false,
    });
  }

  /** The sign-in an exchange code stands for, leaving the code in place. */
  peekExchangeCode(code: string): OidcSignIn | null {
    const entry = this.exchangeCodeStore.get(code);
    if (!entry) {
      return null;
    }
    if (Date.now() > entry.expiresAt) {
      this.exchangeCodeStore.delete(code);
      return null;
    }
    return entry.signIn;
  }

  /**
   * Keeps an exchange code a few minutes longer while the person looks up the
   * authenticator app's code. Only once, so it can't be kept alive forever.
   */
  holdExchangeCode(code: string): void {
    const entry = this.exchangeCodeStore.get(code);
    if (!entry || entry.held || Date.now() > entry.expiresAt) {
      return;
    }
    entry.held = true;
    entry.expiresAt = Date.now() + this.CODE_ENTRY_EXPIRY_MS;
  }

  /**
   * Consume exchange code: return stored sign-in and delete. Returns null if
   * invalid, expired or already used.
   */
  consumeExchangeCode(code: string): OidcSignIn | null {
    const entry = this.exchangeCodeStore.get(code);
    if (!entry) {
      return null;
    }
    this.exchangeCodeStore.delete(code);
    if (Date.now() > entry.expiresAt) {
      return null;
    }
    return entry.signIn;
  }

  /**
   * Start cleanup interval for expired states
   */
  private startCleanupInterval(): void {
    if (this.cleanupInterval) {
      return;
    }

    // Clean up expired states every 5 minutes
    this.cleanupInterval = setInterval(
      () => {
        this.cleanupExpiredStates();
      },
      5 * 60 * 1000,
    );
  }

  /**
   * Clean up expired states and exchange codes
   */
  private cleanupExpiredStates(): void {
    const now = Date.now();
    let cleanedCount = 0;

    for (const [state, stateData] of this.stateStore.entries()) {
      if (now > stateData.expiresAt) {
        this.stateStore.delete(state);
        cleanedCount++;
      }
    }
    for (const [code, entry] of this.exchangeCodeStore.entries()) {
      if (now > entry.expiresAt) {
        this.exchangeCodeStore.delete(code);
        cleanedCount++;
      }
    }

    if (cleanedCount > 0) {
      this.logger.debug(`Cleaned up ${cleanedCount} expired OIDC states/codes`);
    }
  }

  /**
   * Cleanup on module destroy
   */
  onModuleDestroy(): void {
    if (this.cleanupInterval) {
      clearInterval(this.cleanupInterval);
      this.cleanupInterval = null;
    }
  }
}
