import type { Prisma } from 'src/generated/prisma/client';

/**
 * Locks the person's user row until the transaction ends and reads their
 * session version; empty when there is no such person. Handing out tokens
 * and taking them back both hold this lock, so a refresh can't slip a new
 * token past a sign-out that runs at the same moment. A transaction whose
 * first statement updates the user row holds the same lock.
 */
export function lockUser(
  prisma: Pick<Prisma.TransactionClient, '$queryRaw'>,
  userId: string,
) {
  return prisma.$queryRaw<
    { sessionVersion: number }[]
  >`SELECT "sessionVersion" FROM "User" WHERE "id" = ${userId} FOR UPDATE`;
}

/**
 * Written to the user row to end every access token handed out so far; the
 * apps then get a new one with their refresh token, if it is still there.
 */
export const END_ACCESS_TOKENS = {
  sessionVersion: { increment: 1 },
} satisfies Prisma.UserUpdateInput;

/**
 * Access tokens carry the session version they were handed out under (`sv`)
 * and stop working once it changes. Tokens from before it existed count as 0.
 */
export function isSessionEnded(
  tokenVersion: unknown,
  sessionVersion: number,
): boolean {
  return (tokenVersion ?? 0) !== sessionVersion;
}
