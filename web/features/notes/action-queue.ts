import type { QueryClient, QueryKey } from "@tanstack/react-query";
import { HTTPError } from "ky";
import { toast } from "@/components/ui/toast";
import { useAuthStore } from "@/features/auth/store";
import { useSyncStatus } from "@/features/sync/status";
import { createTag } from "@/features/tags/api";
import type { Tag } from "@/features/tags/types";
import { eachLimited } from "@/lib/each";
import { translate } from "@/lib/i18n";
import { newId } from "@/lib/id";
import { isServerless } from "@/lib/local-backend/mode";
import {
  fatesOf,
  type NoteAction,
  noteIdsOf,
  overlayNotes,
  overlayTags,
} from "./action-overlay";
import {
  bulkArchiveNotes,
  bulkDeleteNotes,
  bulkPinNotes,
  deleteNote,
  isRetryableError,
  restoreNote,
  unarchiveNote,
} from "./api";
import { readOutbox } from "./outbox";
import { hasUnsavedEdits, retryAllSaves, savesSettled } from "./save-queues";
import type { Note } from "./types";

// Note actions other than text edits (trash, restore, pin, archive, and tags
// made in a note) wait here, on the device, until the server has them: sent
// at once when it can be reached, otherwise after a reload or once it's back.
// The lists show them done meanwhile (see action-overlay.ts).

export type { NoteAction } from "./action-overlay";

interface QueuedAction {
  id: string;
  action: NoteAction;
  /** The notes as they were, to show them again where an undo puts them. */
  snapshots?: Note[];
}

/** "sent": the server has it. "queued": it goes once the server answers. */
export type ActionOutcome = "sent" | "queued";

const RETRY_MS = 2000;
const MAX_RETRY_MS = 30_000;

let queryClient: QueryClient | null = null;
let stopWatching: (() => void) | null = null;
/** Queued but not yet shown in the lists, e.g. a card still burning away. */
const hidden = new Set<string>();
const waiters = new Map<
  string,
  {
    resolve: (outcome: ActionOutcome) => void;
    reject: (error: unknown) => void;
  }
>();
let inFlight: string | null = null;
let draining: Promise<void> | null = null;
let rerun = false;
let retryTimer: number | undefined;
let retryDelay = RETRY_MS;

// Without a server the app answers itself, connection or not.
const reachable = () => isServerless || useSyncStatus.getState().online;

function storageKey() {
  const userId = useAuthStore.getState().user?.id;
  return userId ? `anchor-actions:${userId}` : null;
}

export function readActions(): QueuedAction[] {
  const key = storageKey();
  if (!key || typeof localStorage === "undefined") return [];
  try {
    return JSON.parse(localStorage.getItem(key) ?? "[]") as QueuedAction[];
  } catch {
    return [];
  }
}

function writeActions(actions: QueuedAction[]) {
  const key = storageKey();
  if (!key) return;
  try {
    if (actions.length) localStorage.setItem(key, JSON.stringify(actions));
    else localStorage.removeItem(key);
  } catch {
    // Storage full: try again without the snapshots, which only help undo.
    try {
      localStorage.setItem(
        key,
        JSON.stringify(actions.map(({ id, action }) => ({ id, action }))),
      );
    } catch {
      // Still sent while the tab stays open.
    }
  }
}

/** Notes known anywhere in the cache, or kept with a waiting action. */
function knownNotes(actions: QueuedAction[]): (id: string) => Note | undefined {
  const found = new Map<string, Note>();
  for (const { snapshots } of actions)
    for (const note of snapshots ?? []) found.set(note.id, note);
  for (const [, data] of queryClient?.getQueriesData<unknown>({
    queryKey: ["notes"],
  }) ?? []) {
    const notes = Array.isArray(data) ? data : data ? [data] : [];
    for (const note of notes as Note[])
      if (note && typeof note.id === "string") found.set(note.id, note);
  }
  return (id) => found.get(id);
}

function shownActions(actions = readActions()) {
  return actions.filter((a) => !hidden.has(a.id));
}

/** Puts the waiting actions into one query's data, if they change it. */
function overlayQuery(key: QueryKey, actions = shownActions()) {
  if (!queryClient || !actions.length) return;
  const data = queryClient.getQueryData(key);
  const next =
    key[0] === "tags"
      ? key.length === 1
        ? overlayTags(
            data,
            actions.map((a) => a.action),
          )
        : data
      : overlayNotes(
          key,
          data,
          fatesOf(actions.map((a) => a.action)),
          knownNotes(actions),
        );
  if (next !== data) queryClient.setQueryData(key, next);
}

/** Shows every waiting action in the notes lists and tags. */
function showAll() {
  if (!queryClient) return;
  const actions = shownActions();
  if (!actions.length) return;
  for (const query of queryClient.getQueryCache().getAll()) {
    const root = query.queryKey[0];
    if (root === "notes" || root === "tags")
      overlayQuery(query.queryKey, actions);
  }
}

/** Keeps waiting actions shown when a list comes back from the server. */
function watch(client: QueryClient) {
  stopWatching?.();
  stopWatching = client.getQueryCache().subscribe((event) => {
    if (event.type !== "updated") return;
    if (event.action.type !== "success" || event.action.manual) return;
    const root = event.query.queryKey[0];
    if (root !== "notes" && root !== "tags") return;
    overlayQuery(event.query.queryKey);
  });
}

function settle(id: string, outcome: ActionOutcome | Error) {
  const waiter = waiters.get(id);
  if (!waiter) return;
  waiters.delete(id);
  if (outcome instanceof Error) waiter.reject(outcome);
  else waiter.resolve(outcome);
}

function settleAllQueued() {
  for (const id of [...waiters.keys()]) settle(id, "queued");
}

/** Waits for the notes' text edits to go first, so none lands on a trashed note. */
async function editsBlock(action: NoteAction): Promise<boolean> {
  const ids = noteIdsOf(action);
  if (!ids.length) return false;
  // A note made offline must reach the server before anything is done to it.
  const outbox = readOutbox();
  if (ids.some((id) => outbox[id]?.create)) return true;
  if (!ids.some(hasUnsavedEdits)) return false;
  await Promise.all(ids.map(savesSettled));
  return ids.some(hasUnsavedEdits);
}

async function send(action: NoteAction) {
  switch (action.kind) {
    case "trash":
      if (action.noteIds.length === 1) await deleteNote(action.noteIds[0]);
      else await bulkDeleteNotes(action.noteIds);
      return;
    case "restore":
      await eachLimited(action.noteIds, restoreNote);
      return;
    case "pin":
      await bulkPinNotes(action.noteIds, action.isPinned);
      return;
    case "archive":
      if (action.isArchived) await bulkArchiveNotes(action.noteIds);
      else await eachLimited(action.noteIds, unarchiveNote);
      return;
    case "createTag": {
      const tag = await createTag(action.tag);
      queryClient?.setQueryData<Tag[]>(["tags"], (list) =>
        list ? list.map((t) => (t.id === tag.id ? tag : t)) : list,
      );
      return;
    }
  }
}

/** A note already gone from the server: trashing it again has nothing to do. */
const alreadyDone = (action: NoteAction, error: unknown) =>
  action.kind === "trash" &&
  error instanceof HTTPError &&
  error.response.status === 404;

function retryLater() {
  window.clearTimeout(retryTimer);
  retryTimer = window.setTimeout(() => void drainActions(), retryDelay);
  retryDelay = Math.min(retryDelay * 2, MAX_RETRY_MS);
}

async function drain() {
  let sentAny = false;
  for (;;) {
    const queued = readActions();
    // Tags first: nothing else waits on another action, but notes' edits
    // (which trashing waits for) may wait on a tag.
    const first =
      queued.find((a) => a.action.kind === "createTag") ?? queued[0];
    if (!first) break;
    if (!reachable()) {
      settleAllQueued();
      return;
    }
    if (await editsBlock(first.action)) {
      settleAllQueued();
      retryLater();
      return;
    }
    inFlight = first.id;
    let outcome: "sent" | "retry" | Error;
    try {
      await send(first.action);
      outcome = "sent";
    } catch (error) {
      outcome = alreadyDone(first.action, error)
        ? "sent"
        : isRetryableError(error)
          ? "retry"
          : error instanceof Error
            ? error
            : new Error(String(error));
    } finally {
      inFlight = null;
    }
    if (outcome === "retry") {
      settleAllQueued();
      retryLater();
      return;
    }
    retryDelay = RETRY_MS;
    writeActions(readActions().filter((a) => a.id !== first.id));
    hidden.delete(first.id);
    if (first.action.kind === "createTag") {
      // Notes waiting to be saved with this tag can go now.
      retryAllSaves();
    }
    if (outcome === "sent") {
      sentAny = true;
      settle(first.id, "sent");
    } else {
      // Asked for here, it shows its own error; from before a reload, say so.
      if (waiters.has(first.id)) settle(first.id, outcome);
      else
        toast.error(translate("noteHooks.actionQueue")("offlineActionFailed"));
      void queryClient?.invalidateQueries({ queryKey: ["notes"] });
      void queryClient?.invalidateQueries({ queryKey: ["tags"] });
    }
  }
  // Nothing left to send for whoever still waits (e.g. signed out meanwhile).
  settleAllQueued();
  if (sentAny) {
    void queryClient?.invalidateQueries({ queryKey: ["notes"] });
    void queryClient?.invalidateQueries({ queryKey: ["tags"] });
  }
}

/** Sends the waiting actions, in order, as far as the server lets it. */
export function drainActions(): Promise<void> {
  window.clearTimeout(retryTimer);
  if (draining) {
    // Queued after this run read the queue: it looks again when done.
    rerun = true;
    return draining;
  }
  draining = (async () => {
    do {
      rerun = false;
      await drain();
    } while (rerun);
  })().finally(() => {
    draining = null;
  });
  return draining;
}

/**
 * Keeps [action] on the device and sends it as soon as it can. `hidden`
 * leaves the lists as they are until showNoteAction, e.g. while a card
 * burns away. `outcome` answers once the first try is over: "queued" when
 * the server can't be reached, an error when it refused. The notes are
 * kept with it as they are now (`snapshots`), for an undo to show them again.
 */
export function queueNoteAction(
  action: NoteAction,
  options: { hidden?: boolean; snapshots?: Note[] } = {},
): { id: string; outcome: Promise<ActionOutcome> } {
  const id = newId();
  const queued: QueuedAction = { id, action };
  const snapshots = options.snapshots ?? snapshotNotes(noteIdsOf(action));
  if (snapshots.length) queued.snapshots = snapshots;
  writeActions([...readActions(), queued]);
  if (options.hidden) hidden.add(id);
  else showAll();
  const outcome = new Promise<ActionOutcome>((resolve, reject) =>
    waiters.set(id, { resolve, reject }),
  );
  // Without a query client yet (the app is still starting), it goes later.
  if (queryClient) void drainActions();
  else settle(id, "queued");
  return { id, outcome };
}

/** Shows a hidden action in the lists. */
export function showNoteAction(id: string) {
  if (!hidden.delete(id)) return;
  showAll();
}

/** A tag made here that the server may not have yet, ready to use at once. */
export function queueNewTag(
  name: string,
  color?: string,
): { tag: Tag; outcome: Promise<ActionOutcome> } {
  const tag = { id: newId(), name, ...(color ? { color } : {}) };
  const { outcome } = queueNoteAction({ kind: "createTag", tag });
  return { tag: { ...tag, version: 0, position: null }, outcome };
}

/** Tags made offline that the server doesn't have yet. */
export function pendingTagIds(): Set<string> {
  return new Set(
    readActions().flatMap(({ action }) =>
      action.kind === "createTag" ? [action.tag.id] : [],
    ),
  );
}

export function hasPendingActions() {
  return readActions().length > 0 || inFlight !== null;
}

/** Starts sending what was kept from before a reload, and shows it. */
export function restoreActions(client: QueryClient) {
  queryClient = client;
  watch(client);
  showAll();
  void drainActions();
}

/** Notes as they are now, kept with an action for undo to show them again. */
export function snapshotNotes(ids: readonly string[]): Note[] {
  const known = knownNotes([]);
  return ids.flatMap((id) => {
    const note = known(id);
    return note ? [note] : [];
  });
}

if (typeof window !== "undefined")
  window.addEventListener("online", () => void drainActions());
