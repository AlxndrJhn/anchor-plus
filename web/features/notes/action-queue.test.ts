import { QueryClient } from "@tanstack/react-query";
import { HTTPError } from "ky";
import { beforeEach, describe, expect, it, vi } from "vitest";
import type { Note } from "./types";

const deleteNote = vi.fn<(id: string) => Promise<void>>();
const bulkPinNotes = vi.fn<(ids: string[], pin: boolean) => Promise<unknown>>();
const createTag =
  vi.fn<(tag: { id: string; name: string }) => Promise<unknown>>();
vi.mock("./api", () => ({
  deleteNote: (id: string) => deleteNote(id),
  bulkDeleteNotes: vi.fn(),
  bulkPinNotes: (ids: string[], pin: boolean) => bulkPinNotes(ids, pin),
  bulkArchiveNotes: vi.fn(),
  restoreNote: vi.fn(),
  unarchiveNote: vi.fn(),
  isRetryableError: (error: unknown) => !(error instanceof HTTPError),
}));
vi.mock("@/features/tags/api", () => ({
  createTag: (tag: { id: string; name: string }) => createTag(tag),
}));
vi.mock("@/components/ui/toast", () => ({
  toast: { error: vi.fn(), info: vi.fn() },
}));
const unsaved = new Set<string>();
const retryAllSaves = vi.fn();
vi.mock("./save-queues", () => ({
  hasUnsavedEdits: (id: string) => unsaved.has(id),
  savesSettled: () => Promise.resolve(),
  retryAllSaves: () => retryAllSaves(),
}));

const store = new Map<string, string>();
const localStorage = {
  getItem: (key: string) => store.get(key) ?? null,
  setItem: (key: string, value: string) => store.set(key, value),
  removeItem: (key: string) => store.delete(key),
};
vi.stubGlobal("localStorage", localStorage);
vi.stubGlobal("window", {
  localStorage,
  setTimeout: () => 0,
  clearTimeout: () => {},
  addEventListener: () => {},
});

let online = true;
let syncStatus: typeof import("@/features/sync/status") | null = null;
/** Stands in for the sync status; a reload keeps whether we're online. */
const useSyncStatus = {
  setState: ({ online: next }: { online: boolean }) => {
    online = next;
    syncStatus?.useSyncStatus.setState({ online: next });
  },
};

const httpError = (status: number) =>
  new HTTPError(
    new Response(null, { status }),
    new Request("http://x/"),
    {} as never,
  );

const note = (id: string): Note => ({
  id,
  title: id,
  content: "",
  isPinned: false,
  isArchived: false,
  background: null,
  tagIds: [],
  state: "active",
  version: 1,
  createdAt: "",
  updatedAt: "",
  userId: "u1",
  permission: "owner",
});

/** The queue as a fresh page load finds it, with what was kept on the device. */
async function load() {
  vi.resetModules();
  const { useAuthStore } = await import("@/features/auth/store");
  useAuthStore.setState({ user: { id: "u1" } as never });
  syncStatus = await import("@/features/sync/status");
  syncStatus.useSyncStatus.setState({ online });
  const queue = await import("./action-queue");
  const client = new QueryClient();
  client.setQueryData(["notes", null], [note("a"), note("b")]);
  client.setQueryData(["tags"], []);
  return { queue, client };
}

const kept = () => JSON.parse(store.get("anchor-actions:u1") ?? "[]");
const listed = (client: QueryClient) =>
  (client.getQueryData<Note[]>(["notes", null]) ?? []).map((n) => n.id);

beforeEach(() => {
  store.clear();
  unsaved.clear();
  vi.clearAllMocks();
  online = true;
});

describe("action queue", () => {
  it("keeps a trash made offline through a reload and sends it once back", async () => {
    useSyncStatus.setState({ online: false });
    let { queue, client } = await load();
    queue.restoreActions(client);

    const trash = queue.queueNoteAction({ kind: "trash", noteIds: ["a"] });
    await expect(trash.outcome).resolves.toBe("queued");
    expect(listed(client)).toEqual(["b"]);
    expect(deleteNote).not.toHaveBeenCalled();

    // Reloaded, still offline: the card stays gone.
    ({ queue, client } = await load());
    queue.restoreActions(client);
    expect(listed(client)).toEqual(["b"]);
    expect(kept()).toHaveLength(1);

    useSyncStatus.setState({ online: true });
    deleteNote.mockResolvedValue();
    await queue.drainActions();
    expect(deleteNote).toHaveBeenCalledWith("a");
    expect(kept()).toEqual([]);
    expect(queue.hasPendingActions()).toBe(false);
  });

  it("sends at once when online", async () => {
    const { queue, client } = await load();
    queue.restoreActions(client);
    bulkPinNotes.mockResolvedValue({ count: 1 });
    const pin = queue.queueNoteAction({
      kind: "pin",
      noteIds: ["b"],
      isPinned: true,
    });
    await expect(pin.outcome).resolves.toBe("sent");
    expect(bulkPinNotes).toHaveBeenCalledWith(["b"], true);
    expect(kept()).toEqual([]);
  });

  it("keeps it when the server can't be reached, and says so", async () => {
    const { queue, client } = await load();
    queue.restoreActions(client);
    deleteNote.mockRejectedValueOnce(new TypeError("Failed to fetch"));
    const trash = queue.queueNoteAction({ kind: "trash", noteIds: ["a"] });
    await expect(trash.outcome).resolves.toBe("queued");
    expect(kept()).toHaveLength(1);
  });

  it("drops a refused action and answers with the error", async () => {
    const { queue, client } = await load();
    queue.restoreActions(client);
    bulkPinNotes.mockRejectedValueOnce(httpError(403));
    const pin = queue.queueNoteAction({
      kind: "pin",
      noteIds: ["a"],
      isPinned: true,
    });
    await expect(pin.outcome).rejects.toBeInstanceOf(HTTPError);
    expect(kept()).toEqual([]);
  });

  it("counts a note already gone as trashed", async () => {
    const { queue, client } = await load();
    queue.restoreActions(client);
    deleteNote.mockRejectedValueOnce(httpError(404));
    const trash = queue.queueNoteAction({ kind: "trash", noteIds: ["a"] });
    await expect(trash.outcome).resolves.toBe("sent");
  });

  it("leaves the lists alone while hidden, e.g. during a burn", async () => {
    useSyncStatus.setState({ online: false });
    const { queue, client } = await load();
    queue.restoreActions(client);
    const trash = queue.queueNoteAction(
      { kind: "trash", noteIds: ["a"] },
      { hidden: true },
    );
    expect(listed(client)).toEqual(["a", "b"]);
    queue.showNoteAction(trash.id);
    expect(listed(client)).toEqual(["b"]);
  });

  it("waits for the note's text edits before trashing it", async () => {
    const { queue, client } = await load();
    queue.restoreActions(client);
    unsaved.add("a");
    const trash = queue.queueNoteAction({ kind: "trash", noteIds: ["a"] });
    await expect(trash.outcome).resolves.toBe("queued");
    expect(deleteNote).not.toHaveBeenCalled();
    unsaved.clear();
    deleteNote.mockResolvedValue();
    await queue.drainActions();
    expect(deleteNote).toHaveBeenCalledWith("a");
  });

  it("makes a tag offline that is usable at once and sent later, first", async () => {
    useSyncStatus.setState({ online: false });
    const { queue, client } = await load();
    queue.restoreActions(client);
    queue.queueNoteAction({ kind: "trash", noteIds: ["a"] });
    const { tag, outcome } = queue.queueNewTag("Offline");
    await expect(outcome).resolves.toBe("queued");
    expect(client.getQueryData<{ id: string }[]>(["tags"])).toEqual([
      expect.objectContaining({ id: tag.id, name: "Offline" }),
    ]);
    expect(queue.pendingTagIds().has(tag.id)).toBe(true);

    useSyncStatus.setState({ online: true });
    const order: string[] = [];
    createTag.mockImplementation(async (t) => {
      order.push("tag");
      return { ...t, version: 1 };
    });
    deleteNote.mockImplementation(async () => {
      order.push("trash");
    });
    await queue.drainActions();
    expect(order).toEqual(["tag", "trash"]);
    expect(createTag).toHaveBeenCalledWith(
      expect.objectContaining({ id: tag.id, name: "Offline" }),
    );
    expect(retryAllSaves).toHaveBeenCalled();
    expect(queue.pendingTagIds().size).toBe(0);
  });
});
