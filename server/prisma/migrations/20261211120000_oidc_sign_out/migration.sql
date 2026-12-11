-- AlterTable
ALTER TABLE "RefreshToken" ADD COLUMN     "oidcProviderId" TEXT,
ADD COLUMN     "providerIdToken" TEXT,
ADD COLUMN     "providerSid" TEXT;

-- CreateIndex
CREATE INDEX "RefreshToken_providerSid_idx" ON "RefreshToken"("providerSid");
