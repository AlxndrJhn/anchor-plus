/**
 * Constants for OIDC module
 */

// Standard user fields for OIDC user queries
export const OIDC_USER_SELECT = {
  id: true,
  email: true,
  name: true,
  profileImage: true,
  isAdmin: true,
  status: true,
  createdAt: true,
  updatedAt: true,
} as const;

// The state the provider sends back to the callback URL after signing out.
export const SIGNED_OUT_STATE = 'signed-out';

// Back-channel logout tokens: the event they must carry, how old they may be,
// and the clock difference allowed.
export const BACKCHANNEL_LOGOUT_EVENT =
  'http://schemas.openid.net/event/backchannel-logout';
export const LOGOUT_TOKEN_MAX_AGE = '10m';
export const PROVIDER_JWT_CLOCK_TOLERANCE_SECONDS = 60;
