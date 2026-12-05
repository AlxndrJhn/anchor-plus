import { QueryClient } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { UploadError } from "@/lib/api/upload";

const uploadAttachment =
  vi.fn<(noteId: string, file: File) => Promise<{ id: string }>>();
vi.mock("./api", () => ({
  uploadAttachment: (noteId: string, file: File) =>
    uploadAttachment(noteId, file),
}));
vi.mock("@/components/ui/toast", () => ({
  toast: { error: vi.fn(), info: vi.fn() },
}));
const outbox: Record<string, { create?: boolean }> = {};
vi.mock("./outbox", () => ({ readOutbox: () => outbox }));
vi.stubGlobal("window", {
  setTimeout: () => 0,
  clearTimeout: () => {},
  addEventListener: () => {},
});

const { useSyncStatus } = await import("@/features/sync/status");
const queue = await import("./upload-queue");

const file = () => new File(["x"], "photo.png", { type: "image/png" });
const states = () =>
  queue.useUploadQueue.getState().uploads.map((u) => u.state);

beforeEach(() => {
  vi.clearAllMocks();
  for (const key of Object.keys(outbox)) delete outbox[key];
  queue.useUploadQueue.setState({ uploads: [] });
  useSyncStatus.setState({ online: true });
  queue.setUploadQueryClient(new QueryClient());
});

describe("upload queue", () => {
  it("keeps a file added offline and sends it once back", async () => {
    useSyncStatus.setState({ online: false });
    const { outcome } = queue.queueUpload("n1", file());
    await expect(outcome).resolves.toBe("queued");
    expect(states()).toEqual(["waiting"]);
    expect(queue.hasPendingUploads()).toBe(true);
    expect(uploadAttachment).not.toHaveBeenCalled();

    useSyncStatus.setState({ online: true });
    uploadAttachment.mockResolvedValue({ id: "a1" });
    queue.retryAllUploads();
    await vi.waitFor(() => expect(states()).toEqual([]));
    expect(uploadAttachment).toHaveBeenCalledWith("n1", expect.any(File));
    expect(queue.hasPendingUploads()).toBe(false);
  });

  it("waits when the connection drops mid-upload", async () => {
    uploadAttachment.mockRejectedValueOnce(new Error("unreachable"));
    const { outcome } = queue.queueUpload("n1", file());
    await expect(outcome).resolves.toBe("queued");
    expect(states()).toEqual(["waiting"]);
  });

  it("waits for a note made offline to reach the server first", async () => {
    outbox.n1 = { create: true };
    const { outcome } = queue.queueUpload("n1", file());
    await expect(outcome).resolves.toBe("queued");
    expect(uploadAttachment).not.toHaveBeenCalled();
  });

  it("stops at a refusal, which no longer counts as unsaved", async () => {
    uploadAttachment.mockRejectedValueOnce(new UploadError("too big", 413));
    const { outcome } = queue.queueUpload("n1", file());
    await expect(outcome).resolves.toBe("failed");
    expect(states()).toEqual(["failed"]);
    expect(queue.hasPendingUploads()).toBe(false);
  });
});
