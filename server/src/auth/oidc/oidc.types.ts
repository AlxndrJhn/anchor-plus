/**
 * Shared OIDC types.
 */

export interface OidcUserClaims {
  email: string;
  name: string;
  subject: string;
  picture?: string;
  /** The provider's `email_verified` claim was true. */
  emailVerified: boolean;
}

export interface OidcConfig {
  enabled: boolean;
  providerName: string;
  issuerUrl?: string;
  clientId?: string;
  clientSecret?: string;
  /** A separate public client for the phone app, which can't keep a secret. */
  mobileClientId?: string;
  disableInternalAuth: boolean;
  /** Signing out of Anchor+ or of the provider signs out of both. */
  syncSignOut: boolean;
}

/** One sign-in provider, of the several there can be. */
export interface OidcProvider {
  /** Its slug, in its callback URL; "default" for the first. */
  id: string;
  name: string;
  enabled: boolean;
  issuerUrl?: string;
  clientId?: string;
  clientSecret?: string;
  /** A separate public client for the phone app, which can't keep a secret. */
  mobileClientId?: string;
  /** Signing out of Anchor+ or of the provider signs out of both. */
  syncSignOut: boolean;
  source: 'env' | 'database';
}

/**
 * The provider sign-in a session began with, kept with the session so
 * signing out can end it there too.
 */
export interface ProviderSession {
  providerId: string;
  /** The provider's own session ID, when its ID token has one. */
  sid?: string;
  idToken?: string;
}

/** How an app signs out of the provider after signing out of Anchor+. */
export interface ProviderSignOut {
  /** The provider's sign-out page, for the browser; back to the callback. */
  url: string;
  /** For the phone, which opens the provider's page itself. */
  idTokenHint: string;
  endSessionEndpoint: string;
  authorizationEndpoint: string;
  tokenEndpoint: string;
}

/** Which provider account a sign-in came from, for linking it. */
export interface OidcIdentityKey {
  /** The provider's issuer, normalized (no trailing slash). */
  issuer: string;
  /** The first provider also claims the links made before there were more. */
  isPrimary: boolean;
}

interface OidcUserPayload {
  id: string;
  email: string;
  name: string;
  profileImage: string | null;
  isAdmin: boolean;
  status: string;
  createdAt: Date;
  updatedAt: Date;
}

export interface OidcAuthResult {
  access_token: string;
  refresh_token: string;
  user: OidcUserPayload;
  redirectUrl?: string;
}

/**
 * The provider vouched for this person. No session exists yet: it is handed
 * out when the one-time code is exchanged, after the authenticator app's code
 * when the account has one.
 */
export interface OidcSignIn {
  userId: string;
  redirectUrl: string;
  provider?: ProviderSession;
}
