import { describe, expect, it } from 'vitest';
import { isSessionEnded } from './session-lock';

describe('isSessionEnded', () => {
  it('keeps a token handed out under the current version', () => {
    expect(isSessionEnded(2, 2)).toBe(false);
  });

  it('ends a token from before a sign-out everywhere', () => {
    expect(isSessionEnded(1, 2)).toBe(true);
  });

  it('counts a token without a version as version 0', () => {
    expect(isSessionEnded(undefined, 0)).toBe(false);
    expect(isSessionEnded(undefined, 1)).toBe(true);
  });

  it('ends a token whose version is not a number', () => {
    expect(isSessionEnded('0', 0)).toBe(true);
  });
});
