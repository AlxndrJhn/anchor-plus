import type { QueryClient } from "@tanstack/react-query";
import { create } from "zustand";
import { useSyncStatus } from "@/features/sync/status";
import { isStorageFull, toastStorageFull, UploadError } from "@/lib/api/upload";
import { isServerless } from "@/lib/local-backend/mode";
import { idbDelete, idbEntries, idbSet } from "@/lib/offline/idb";
import { uploadAttachment } from "./api";
import { attachmentKindOf } from "./constants";
import { readOutbox } from "./outbox";
import type { NoteAttachment } from "./types";

// Files added to notes, kept on the device (IndexedDB) until the server has
// them: one that can't go up offline waits there through navigation and
// reloads, and goes once the server is back.

export type UploadState = "sending" | "waiting" | "failed";

export interface QueuedUpload {
  key: string;
  noteId: string;
  file: File;
  kind: ReturnType<typeof attachmentKindOf>;
  /** 0 to 1, or null while the browser can't tell. */
  progress: number | null;
  state: UploadState;
  controller: AbortController;
}

export type UploadOutcome = "added" | "queued" | "failed" | "canceled";

interface StoredUpload {
  key: string;
  noteId: string;
  file: File;
}

const PREFIX = "upload:";
const RETRY_MS = 3000;
const MAX_RETRY_MS = 30_000;

export const useUploadQueue = create<{ uploads: QueuedUpload[] }>(() => ({
  uploads: [],
}));

let queryClient: QueryClient | null = null;
let serial = 0;
let retryTimer: number | undefined;
let retryDelay = RETRY_MS;
const beforeChange = new Set<() => void>();

/** Runs [fn] just before tiles come or go, e.g. to animate the strip. */
export function onUploadsChange(fn: () => void) {
  beforeChange.add(fn);
  return () => {
    beforeChange.delete(fn);
  };
}

function change(
  update: (uploads: QueuedUpload[]) => QueuedUpload[],
  animate = false,
) {
  if (animate) for (const fn of beforeChange) fn();
  useUploadQueue.setState((s) => ({ uploads: update(s.uploads) }));
}

const patch = (key: string, next: Partial<QueuedUpload>) =>
  change((list) => list.map((u) => (u.key === key ? { ...u, ...next } : u)));

const find = (key: string) =>
  useUploadQueue.getState().uploads.find((u) => u.key === key);

const reachable = () => isServerless || useSyncStatus.getState().online;

/** Network trouble or a server that's struggling: worth trying again later. */
const isWorthRetrying = (error: unknown) =>
  !(error instanceof UploadError) ||
  error.status >= 500 ||
  error.status === 408 ||
  error.status === 429;

function retryLater() {
  window.clearTimeout(retryTimer);
  retryTimer = window.setTimeout(retryAllUploads, retryDelay);
  retryDelay = Math.min(retryDelay * 2, MAX_RETRY_MS);
}

async function send(key: string): Promise<UploadOutcome> {
  const upload = find(key);
  if (!upload) return "canceled";
  // A note made offline must reach the server before its files can.
  if (!reachable() || readOutbox()[upload.noteId]?.create) {
    patch(key, { state: "waiting", progress: null });
    retryLater();
    return "queued";
  }
  const controller = new AbortController();
  patch(key, { state: "sending", progress: null, controller });
  try {
    const saved = await uploadAttachment(upload.noteId, upload.file, {
      signal: controller.signal,
      onProgress: (done) => patch(key, { progress: done }),
    });
    retryDelay = RETRY_MS;
    queryClient?.setQueryData(
      ["attachment-file", upload.noteId, saved.id],
      upload.file,
    );
    for (const fn of beforeChange) fn();
    queryClient?.setQueryData<NoteAttachment[]>(
      ["attachments", upload.noteId],
      (list = []) => [saved, ...list.filter((a) => a.id !== saved.id)],
    );
    change((list) => list.filter((u) => u.key !== key));
    void idbDelete(PREFIX + key);
    void queryClient?.invalidateQueries({ queryKey: ["notes"] });
    return "added";
  } catch (error) {
    if (controller.signal.aborted) return "canceled";
    if (isWorthRetrying(error)) {
      patch(key, { state: "waiting", progress: null });
      retryLater();
      return "queued";
    }
    if (isStorageFull(error)) toastStorageFull(error);
    // Refused: it stays on screen to try again by hand, but not after a reload.
    patch(key, { state: "failed", progress: null });
    void idbDelete(PREFIX + key);
    return "failed";
  }
}

/** Adds [file] to note [noteId] now, or as soon as the server can take it. */
export function queueUpload(noteId: string, file: File) {
  const key = `q${Date.now().toString(36)}${++serial}`;
  const upload: QueuedUpload = {
    key,
    noteId,
    file,
    kind: attachmentKindOf(file.type),
    progress: null,
    state: "sending",
    controller: new AbortController(),
  };
  change((list) => [upload, ...list], true);
  const stored = idbSet(PREFIX + key, {
    key,
    noteId,
    file,
  } satisfies StoredUpload);
  return {
    key,
    // Kept on the device before it goes, so a reload during it loses nothing.
    outcome: stored.then(() => send(key)),
  };
}

export function retryUpload(key: string): Promise<UploadOutcome> {
  const upload = find(key);
  if (!upload) return Promise.resolve("canceled");
  if (upload.state === "failed")
    void idbSet(PREFIX + key, {
      key,
      noteId: upload.noteId,
      file: upload.file,
    } satisfies StoredUpload);
  return send(key);
}

export function cancelUpload(key: string) {
  find(key)?.controller.abort();
  change((list) => list.filter((u) => u.key !== key), true);
  void idbDelete(PREFIX + key);
}

/** Sends every waiting file now, without waiting out the backoff. */
export function retryAllUploads() {
  window.clearTimeout(retryTimer);
  for (const upload of useUploadQueue.getState().uploads)
    if (upload.state === "waiting") void send(upload.key);
}

export function hasPendingUploads() {
  return useUploadQueue
    .getState()
    .uploads.some((u) => u.state === "sending" || u.state === "waiting");
}

/** Brings back the files kept from before a reload and sends them. */
export async function restoreUploads(client: QueryClient) {
  queryClient = client;
  const known = new Set(useUploadQueue.getState().uploads.map((u) => u.key));
  const stored = (await idbEntries<StoredUpload>()).filter(
    ([name, value]) =>
      name.startsWith(PREFIX) && value?.file && !known.has(value.key),
  );
  if (!stored.length) return;
  change((list) => [
    ...stored.map(
      ([, { key, noteId, file }]): QueuedUpload => ({
        key,
        noteId,
        file,
        kind: attachmentKindOf(file.type),
        progress: null,
        state: "waiting",
        controller: new AbortController(),
      }),
    ),
    ...list,
  ]);
  retryAllUploads();
}

/** For uploads started before restoreUploads ran. */
export function setUploadQueryClient(client: QueryClient) {
  queryClient = client;
}

if (typeof window !== "undefined")
  window.addEventListener("online", retryAllUploads);
