"use client";

import {
  type QueryClient,
  useMutation,
  useQuery,
  useQueryClient,
} from "@tanstack/react-query";
import { HTTPError } from "ky";
import { useSearchParams } from "next/navigation";
import Delta, { type Op } from "quill-delta";
import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { toast } from "@/components/ui/toast";
import { getAccessToken } from "@/features/auth";
import { CollabSession } from "@/features/notes/collab/session";
import { useSyncStatus } from "@/features/sync";
import { refreshAccessToken } from "@/lib/api/client";
import { translate } from "@/lib/i18n";
import { newId } from "@/lib/id";
import { basePath, isServerless } from "@/lib/local-backend/mode";
import {
  createNote,
  flushNoteUpdate,
  getNote,
  isRetryableError,
  permanentDeleteNote,
  saveNote,
} from "../api";
import {
  discardBlankNote,
  holdsNothingElse,
  isDraftBlank,
} from "../blank-note";
import { outboxEntry } from "../outbox";
import { cacheSavedNote } from "../queries";
import {
  isStoredContentEmpty,
  parseStoredContent,
  stringifyDelta,
} from "../quill";
import {
  draftUpdate,
  flushUpdate,
  type NoteDraft,
  noteDraftsEqual,
  noteToDraft,
  personalChanges,
  rebaseDraft,
  replacesText,
  type SaveFailure,
  sameReminder,
  toReminderInput,
} from "../save-queue";
import {
  keepConflictCopy,
  keepNewNote,
  noteSaveQueue,
  releaseSaveQueue,
} from "../save-queues";
import { draftTitle } from "../title";
import type {
  CreateNoteDto,
  Note,
  NoteReminder,
  ReminderRecurrence,
  UpdateNoteDto,
} from "../types";
import { useRefreshNotes } from "./use-refresh-notes";

const autoSaveDelayMs = 1000;
const longestSaveWaitMs = 10_000;

const conflictToastId = "note-conflict";

function getStoredNoteKey(noteId: string) {
  return `note-${noteId}`;
}

// Written by the note card so the editor can paint before the fetch lands.
function readStoredNote(noteId: string): Note | null {
  if (typeof window === "undefined") return null;

  try {
    const stored = sessionStorage.getItem(getStoredNoteKey(noteId));
    return stored ? (JSON.parse(stored) as Note) : null;
  } catch {
    return null;
  }
}

/** The note as a loaded notes list has it. */
function cachedListNote(queryClient: QueryClient, noteId: string) {
  for (const [, data] of queryClient.getQueriesData<unknown>({
    queryKey: ["notes"],
  })) {
    if (!Array.isArray(data)) continue;
    const found = (data as Note[]).find((n) => n?.id === noteId);
    if (found) return found;
  }
  return null;
}

const createFields = (id: string, draft: NoteDraft): CreateNoteDto => ({
  id,
  title: draft.title,
  content: draft.content || undefined,
  isPinned: draft.isPinned,
  background: draft.background,
  tagIds: draft.tagIds,
});

const textChanged = (draft: NoteDraft, saved: NoteDraft) =>
  draft.title !== saved.title || draft.content !== saved.content;

const sameTags = (a: string[], b: string[]) =>
  a.length === b.length && a.every((id, index) => id === b[index]);

/**
 * Hides a note's card until the returned function runs. Lists hear of a cache
 * change only after they paint.
 */
function hideCard(id: string) {
  const style = document.createElement("style");
  style.textContent = `.nc[data-flip="${CSS.escape(id)}"]{display:none}`;
  document.head.append(style);
  return () => style.remove();
}

function forgetNote(queryClient: QueryClient, id: string) {
  queryClient.removeQueries({ queryKey: ["notes", id], exact: true });
  for (const [key, list] of queryClient.getQueriesData<Note[]>({
    queryKey: ["notes"],
  }))
    if (Array.isArray(list) && list.some((note) => note.id === id))
      queryClient.setQueryData(
        key,
        list.filter((note) => note.id !== id),
      );
}

/** While a session is live, it's what changes the title, text and background. */
function withoutSessionFields(update: UpdateNoteDto, isLive: boolean) {
  if (!isLive) return update;
  const { title: _title, content: _content, background: _bg, ...rest } = update;
  return rest;
}

export function useNoteEditor({
  routeId,
  onCreated,
  onOpenHistory,
}: {
  routeId: string;
  onCreated: (id: string) => void;
  onOpenHistory: () => void;
}) {
  const searchParams = useSearchParams();
  const queryClient = useQueryClient();
  const refreshLists = useRefreshNotes();
  const [createdId, setCreatedId] = useState<string | null>(null);
  const noteId = createdId ?? routeId;
  const isNew = noteId === "new";

  const [title, setTitle] = useState("");
  const [content, setContent] = useState("");
  const [isPinned, setIsPinned] = useState(false);
  const [isArchived, setIsArchived] = useState(false);
  const [startTagIds] = useState<string[]>(() => {
    const tagIdFromUrl = searchParams.get("tagId");
    return isNew && tagIdFromUrl ? [tagIdFromUrl] : [];
  });
  const [selectedTagIds, setSelectedTagIds] = useState(startTagIds);
  const [background, setBackground] = useState<string | null>(null);
  const [reminder, setReminder] = useState<NoteReminder | null>(null);
  const [lastSaved, setLastSaved] = useState<NoteDraft | null>(null);
  const [isSavingDraft, setIsSavingDraft] = useState(false);
  const [isSaveStuck, setIsSaveStuck] = useState(false);
  const [saveFailure, setSaveFailure] = useState<SaveFailure | null>(null);
  const [historyOpen, setHistoryOpen] = useState(false);
  // A file went to the note on this visit, so leaving it empty keeps it.
  const [hasHadFiles, setHasHadFiles] = useState(false);
  // Set once the note is archived, trashed or deleted: leaving keeps it.
  const keepsNote = useRef(false);

  const titleInputRef = useRef<HTMLTextAreaElement | null>(null);
  const hydratedNoteIdRef = useRef<string | null>(null);
  const pendingCreateNoteRef = useRef<Promise<Note> | null>(null);
  const noteVersionRef = useRef<number | undefined>(undefined);
  // The reminder the server last told us about.
  const serverReminderRef = useRef<NoteReminder | null>(null);
  // The same for this person's tags and pin.
  const serverPersonalRef = useRef({ tagIds: [] as string[], isPinned: false });

  const replacesOtherEdit = useRef(false);
  // Edits that waited for the server, here or kept from before a reload.
  const editedOffline = useRef(!isNew && !!outboxEntry(noteId));
  const [newNoteId] = useState(newId);
  const queueId = isNew ? newNoteId : noteId;
  const { queue, live } = noteSaveQueue(queueId);

  // Painted before the fetch lands, and shown read-only if it can't.
  const [storedNote] = useState<Note | null>(() =>
    isNew
      ? null
      : (readStoredNote(noteId) ?? cachedListNote(queryClient, noteId)),
  );

  useEffect(() => {
    if (typeof window === "undefined" || isNew) return;
    sessionStorage.removeItem(getStoredNoteKey(noteId));
  }, [isNew, noteId]);

  const {
    data: noteFromApi,
    isLoading,
    isPlaceholderData,
    error: noteError,
    refetch: refetchNote,
  } = useQuery({
    queryKey: ["notes", noteId],
    queryFn: () => getNote(noteId),
    enabled: !isNew,
    placeholderData: storedNote ?? undefined,
    staleTime: 0,
    refetchOnMount: "always",
  });

  const online = useSyncStatus((s) => s.online);
  // A note made offline that the server doesn't have yet.
  const [madeOffline] = useState(() => !isNew && !!outboxEntry(noteId)?.create);
  // Offline, the copy kept on this device is edited; the edits go up later.
  const isOfflineCopy =
    !isNew &&
    !!storedNote &&
    (isPlaceholderData || !noteFromApi) &&
    (!online ||
      madeOffline ||
      (!!noteError && !(noteError instanceof HTTPError)));
  const note = isNew
    ? null
    : (noteFromApi ?? (isOfflineCopy ? storedNote : null));

  const isOwner = note ? note.permission === "owner" : true;
  const isViewer = note ? note.permission === "viewer" : false;
  const isEditor = note ? note.permission === "editor" : false;

  const isFrozen = !!note?.isFrozen;
  const isReadOnly = note
    ? note.state === "trashed" || isViewer || isFrozen
    : false;
  const canSaveDraft = note ? note.state !== "trashed" : true;
  const canUpload = isOwner || isEditor;

  const draft = useMemo<NoteDraft>(
    () => ({
      title: draftTitle(title),
      content,
      isPinned,
      background,
      tagIds: selectedTagIds,
      reminder,
    }),
    [title, content, isPinned, background, selectedTagIds, reminder],
  );

  const latestDraft = useRef(draft);
  latestDraft.current = draft;
  const mounted = useRef(true);
  useEffect(() => {
    mounted.current = true;
    return () => {
      mounted.current = false;
    };
  }, []);

  // Editing together, the title, text and background go up through the
  // session; whatever else changes here still goes the usual way.
  const [collab, setCollab] = useState<CollabSession | null>(null);
  // The session's last edits reaching the server once the note closes.
  const collabClosing = useRef<Promise<void> | null>(null);
  const [isCollabLive, setIsCollabLive] = useState(false);
  // Typed text the server doesn't have yet, or turned down.
  const [isCollabPending, setIsCollabPending] = useState(false);
  const [isCollabRejected, setIsCollabRejected] = useState(false);
  const collabLive = useRef(false);
  const collabMeta = useRef<{ title?: string; background?: string | null }>({});
  const lastSavedRef = useRef(lastSaved);
  lastSavedRef.current = lastSaved;
  const canCollab =
    !isNew &&
    !isServerless &&
    !isOfflineCopy &&
    !!note &&
    note.state === "active";

  useEffect(() => {
    if (!canCollab) return;
    const session = new CollabSession({
      target: { noteId, getJwt: getAccessToken },
      refreshJwt: refreshAccessToken,
      getUnsavedBase: () => {
        const saved = lastSavedRef.current;
        return saved && saved.content !== latestDraft.current.content
          ? new Delta(parseStoredContent(saved.content).ops as Op[])
          : null;
      },
      hostSave: () => (queue.sendingDraft() ? queue.settled() : null),
      onLive: (isLive) => {
        collabLive.current = isLive;
        setIsCollabLive(isLive);
      },
      onPending: setIsCollabPending,
      onRejected: setIsCollabRejected,
      onMeta: (meta, joined) => {
        collabMeta.current = { ...collabMeta.current, ...meta };
        // Joining, what was changed here since the last save stays, and the
        // session takes it from there.
        const saved = lastSavedRef.current;
        const here = latestDraft.current;
        const keep = <K extends "title" | "background">(field: K) =>
          joined && !!saved && here[field] !== saved[field];
        if (meta.title !== undefined && !keep("title")) setTitle(meta.title);
        if (meta.background !== undefined && !keep("background"))
          setBackground(meta.background);
      },
      onSaved: (version) => {
        noteVersionRef.current = version;
        queue.setBaseVersion(version);
        // Should the session end, saving goes on from what the server has.
        const server = session.serverDoc;
        if (server) {
          setLastSaved((saved) =>
            saved
              ? {
                  ...saved,
                  content: stringifyDelta({ ops: server.ops }),
                  title: collabMeta.current.title ?? saved.title,
                  background:
                    collabMeta.current.background !== undefined
                      ? collabMeta.current.background
                      : saved.background,
                }
              : saved,
          );
        }
      },
    });
    setCollab(session);
    return () => {
      collabClosing.current = session.close();
      collabLive.current = false;
      collabMeta.current = {};
      setIsCollabLive(false);
      setIsCollabPending(false);
      setIsCollabRejected(false);
      setCollab(null);
    };
  }, [canCollab, noteId, queue]);

  useEffect(() => {
    if (!isCollabLive || !collab) return;
    const known = collabMeta.current;
    const update: { title?: string; background?: string | null } = {};
    if (draft.title !== known.title) update.title = draft.title;
    if (draft.background !== known.background) {
      update.background = draft.background;
    }
    if (Object.keys(update).length === 0) return;
    collabMeta.current = { ...known, ...update };
    collab.setMeta(update);
  }, [collab, isCollabLive, draft.title, draft.background]);

  const hasUnsavedChanges = lastSaved
    ? !noteDraftsEqual(
        isCollabLive
          ? {
              ...draft,
              title: lastSaved.title,
              content: lastSaved.content,
              background: lastSaved.background,
            }
          : draft,
        lastSaved,
      )
    : isNew && (draft.title !== "" || !isStoredContentEmpty(content));

  const applyServerNote = useCallback(
    (serverNote: Note) => {
      const incoming = noteToDraft(serverNote);
      setTitle(incoming.title);
      setContent(incoming.content);
      setIsPinned(incoming.isPinned);
      setBackground(incoming.background);
      setReminder(incoming.reminder);
      setSelectedTagIds(incoming.tagIds);
      setLastSaved(incoming);
      noteVersionRef.current = serverNote.version;
      serverReminderRef.current = incoming.reminder;
      queue.setBaseVersion(serverNote.version);
    },
    [queue],
  );

  // Viewers can't change the text, so the server's copy always wins.
  const applyServerText = useCallback(
    (serverNote: Note) => {
      const incoming = noteToDraft(serverNote);
      setTitle(incoming.title);
      setContent(incoming.content);
      setBackground(incoming.background);
      setLastSaved((saved) =>
        saved
          ? {
              ...saved,
              title: incoming.title,
              content: incoming.content,
              background: incoming.background,
            }
          : saved,
      );
      noteVersionRef.current = serverNote.version;
      queue.setBaseVersion(serverNote.version);
    },
    [queue],
  );

  // Moves what is on screen onto a newer server copy, keeping unsaved edits.
  const rebaseOnto = useCallback(
    (serverNote: Note) => {
      const incoming = noteToDraft(serverNote);
      const base = lastSaved ?? incoming;
      const merge =
        <K extends keyof NoteDraft>(field: K) =>
        (current: NoteDraft[K]) =>
          rebaseDraft({ ...base, [field]: current }, base, incoming)[field];

      setTitle((current) => merge("title")(draftTitle(current)));
      setContent(merge("content"));
      setIsPinned(merge("isPinned"));
      setBackground(merge("background"));
      setSelectedTagIds(merge("tagIds"));
      setReminder(merge("reminder"));
      setLastSaved(incoming);
      noteVersionRef.current = serverNote.version;
      serverReminderRef.current = incoming.reminder;
    },
    [lastSaved],
  );

  const keepOtherEdit = useCallback(() => {
    replacesOtherEdit.current = true;
    toast.info(translate("noteHooks.noteEditor")("changedElsewhereKept"), {
      id: conflictToastId,
      action: {
        label: translate("noteHooks.noteEditor")("history"),
        onClick: () => live.current.openHistory(),
      },
    });
  }, [live]);

  // Text edited offline that was also changed elsewhere: the edit becomes a
  // note of its own and this one shows the other edit. Returns the draft to
  // save here, or null when the texts don't clash.
  const splitOffConflict = useCallback(
    (serverNote: Note): NoteDraft | null => {
      const incoming = noteToDraft(serverNote);
      const base = lastSaved ?? incoming;
      if (!editedOffline.current || !replacesText(draft, base, incoming))
        return null;
      editedOffline.current = false;
      const next = keepConflictCopy(draft, base, incoming);
      applyServerNote(serverNote);
      setIsPinned(next.isPinned);
      setBackground(next.background);
      setSelectedTagIds(next.tagIds);
      setReminder(next.reminder);
      return next;
    },
    [applyServerNote, draft, lastSaved],
  );

  // A new note's caret goes to its text; the editor page puts it there.

  // Fields fill once per note, so background refetches don't reset focus.
  useEffect(() => {
    if (!note || hydratedNoteIdRef.current === note.id) return;

    const hydrated = noteToDraft(note);
    // A save still on its way from an earlier visit holds newer text.
    const shown = queue.newestDraft() ?? hydrated;
    setTitle(shown.title);
    setContent(shown.content);
    setIsPinned(shown.isPinned);
    setSelectedTagIds(shown.tagIds);
    setBackground(shown.background);
    setReminder(shown.reminder);
    setLastSaved(hydrated);
    noteVersionRef.current = note.version;
    serverReminderRef.current = hydrated.reminder;
    serverPersonalRef.current = hydrated;
    queue.setBaseVersion(note.version);
    hydratedNoteIdRef.current = note.id;
  }, [note, queue]);

  // A reminder set elsewhere leaves the note version alone, so the rebase
  // below never sees it.
  useEffect(() => {
    if (!note || hydratedNoteIdRef.current !== note.id) return;

    const incoming = note.reminder ?? null;
    if (sameReminder(incoming, serverReminderRef.current)) return;

    const untouched = sameReminder(reminder, serverReminderRef.current);
    serverReminderRef.current = incoming;
    if (!untouched) return;

    setReminder(incoming);
    setLastSaved((saved) => (saved ? { ...saved, reminder: incoming } : saved));
  }, [note, reminder]);

  // Tags and the pin changed elsewhere (a drop on a sidebar tag, another
  // device) leave the version alone as well.
  useEffect(() => {
    if (!note || hydratedNoteIdRef.current !== note.id) return;
    const incoming = noteToDraft(note);
    const changes = personalChanges(incoming, serverPersonalRef.current, {
      tagIds: selectedTagIds,
      isPinned,
    });
    serverPersonalRef.current = incoming;
    if (changes.tagIds) setSelectedTagIds(changes.tagIds);
    if (changes.isPinned !== undefined) setIsPinned(changes.isPinned);
    if (changes.tagIds || changes.isPinned !== undefined)
      setLastSaved((saved) => (saved ? { ...saved, ...changes } : saved));
  }, [note, selectedTagIds, isPinned]);

  // A newer copy arrived from somewhere else: it replaces what is on screen,
  // apart from any unsaved edit, which stays and goes up next.
  useEffect(() => {
    if (!note || hydratedNoteIdRef.current !== note.id) return;

    const base = noteVersionRef.current;
    if (base !== undefined && note.version <= base) return;

    // Older than the session's text, which is on screen already.
    if (collabLive.current) {
      noteVersionRef.current = note.version;
      queue.setBaseVersion(note.version);
      return;
    }

    if (hasUnsavedChanges) {
      const incoming = noteToDraft(note);
      // The answer to our own save can arrive here before its response does.
      const sent = queue.sendingDraft();
      const isOwnSave =
        !!sent &&
        sent.title === incoming.title &&
        sent.content === incoming.content;
      if (!isOwnSave && replacesText(draft, lastSaved ?? incoming, incoming)) {
        if (splitOffConflict(note)) return;
        keepOtherEdit();
      }
      rebaseOnto(note);
      queue.setBaseVersion(note.version);
      return;
    }

    applyServerNote(note);
  }, [
    note,
    hasUnsavedChanges,
    applyServerNote,
    rebaseOnto,
    queue,
    draft,
    lastSaved,
    keepOtherEdit,
    splitOffConflict,
  ]);

  useEffect(() => {
    if (note) {
      setIsArchived(note.isArchived);
    }
  }, [note]);

  const createRetries = useRef(0);
  const createRetryTimer = useRef<number | undefined>(undefined);
  const createdNote = useRef<Note | null>(null);
  const createWaiters = useRef<((note: Note) => void)[]>([]);
  const createMutation = useMutation({
    // Offline, the create fails at once instead of pausing, and is tried
    // again once the server is back.
    mutationFn: (data: CreateNoteDto) =>
      useSyncStatus.getState().online
        ? createNote(data)
        : Promise.reject(new Error("Offline")),
    networkMode: "always",
    onSuccess: (newNote) => {
      createRetries.current = 0;
      setIsSaveStuck(false);
      // Switching the query to the new id must find the note already there,
      // or the editor would unmount for a loading state.
      queryClient.setQueryData(["notes", newNote.id], newNote);
      for (const [key, list] of queryClient.getQueriesData<Note[]>({
        queryKey: ["notes"],
      })) {
        const tagId = key[1];
        if (
          Array.isArray(list) &&
          (tagId === null || newNote.tagIds?.includes(tagId as string))
        )
          queryClient.setQueryData(key, [
            newNote,
            ...list.filter((note) => note.id !== newNote.id),
          ]);
      }
      queryClient.invalidateQueries({ queryKey: ["notes"] });
      queryClient.invalidateQueries({ queryKey: ["tags"] });

      // Anything typed while the note was being created stays and goes up next.
      hydratedNoteIdRef.current = newNote.id;
      noteVersionRef.current = newNote.version;
      serverReminderRef.current = newNote.reminder ?? null;
      queue.setBaseVersion(newNote.version);
      createdNote.current = newNote;
      window.clearTimeout(createRetryTimer.current);
      for (const resolve of createWaiters.current.splice(0)) resolve(newNote);
      useSyncStatus.getState().setWaiting("new", 0);
      keepNewNote(newNote.id, null);
      if (!mounted.current) {
        const latest = latestDraft.current;
        if (!noteDraftsEqual(latest, noteToDraft(newNote)))
          void saveNote(
            newNote.id,
            draftUpdate(latest, null, {
              isViewer: false,
              baseVersion: newNote.version,
            }),
          );
        return;
      }
      setLastSaved(noteToDraft(newNote));
      setCreatedId(newNote.id);
      onCreated(newNote.id);
      window.history.replaceState(null, "", `${basePath}/notes/${newNote.id}`);
    },
    onError: (error) => {
      if (isRetryableError(error)) {
        setIsSaveStuck(true);
        const delay = Math.min(30_000, 2000 * 2 ** createRetries.current++);
        window.clearTimeout(createRetryTimer.current);
        createRetryTimer.current = window.setTimeout(() => {
          createRetryTimer.current = undefined;
          live.current.save();
        }, delay);
        return;
      }
      setSaveFailure({ status: "failed", httpStatus: null, retryable: false });
    },
  });

  // A note made on this visit that holds nothing goes when you leave it, as
  // if it was never made. One whose saves are stuck on the way up stays.
  const isBlankNew = isNew
    ? !hasUnsavedChanges && !createMutation.isPending
    : createdId !== null &&
      online &&
      !isSaveStuck &&
      !saveFailure &&
      !hasHadFiles &&
      !isArchived &&
      !!note &&
      isDraftBlank(draft, startTagIds) &&
      holdsNothingElse(note, startTagIds);
  const blankToDiscard = useRef<() => string | null>(() => null);
  blankToDiscard.current = () =>
    !isNew &&
    isBlankNew &&
    !keepsNote.current &&
    useSyncStatus.getState().online
      ? noteId
      : null;

  const createAsync = createMutation.mutateAsync;
  const createNewNote = useCallback(() => {
    if (!isNew) {
      return Promise.resolve(note);
    }

    if (createdNote.current) {
      return Promise.resolve(createdNote.current);
    }

    if (pendingCreateNoteRef.current) {
      return pendingCreateNoteRef.current;
    }

    const createPromise = createAsync(
      createFields(newNoteId, latestDraft.current),
    );

    pendingCreateNoteRef.current = createPromise.finally(() => {
      pendingCreateNoteRef.current = null;
    });

    return pendingCreateNoteRef.current;
  }, [createAsync, isNew, newNoteId, note]);

  // Waiting for the editor to show the note just made, as that note.
  const createdShown = useRef<string | null>(null);
  const createdShownWaiters = useRef<((id: string) => void)[]>([]);
  useEffect(() => {
    if (!createdId) return;
    createdShown.current = createdId;
    for (const resolve of createdShownWaiters.current.splice(0))
      resolve(createdId);
  }, [createdId]);
  /**
   * Makes a new note now (once, even with an autosave already making it)
   * and resolves with its id once the editor shows it as that note, so what
   * runs next uses its id. Null if the editor closed meanwhile.
   */
  const ensureCreated = useCallback(async (): Promise<string | null> => {
    if (!isNew) return noteId;
    const made = await createNewNote();
    if (!made || !mounted.current) return null;
    if (createdShown.current === made.id) return made.id;
    return new Promise<string>((resolve) =>
      createdShownWaiters.current.push(resolve),
    );
  }, [createNewNote, isNew, noteId]);

  const wasViewer = useRef(isViewer);
  useEffect(() => {
    const lostEditRights = !wasViewer.current && isViewer;
    wasViewer.current = isViewer;
    if (lostEditRights && lastSaved && textChanged(draft, lastSaved))
      setSaveFailure({ status: "failed", httpStatus: 403, retryable: false });
  }, [isViewer, draft, lastSaved]);

  const handleSaved = useCallback(
    (savedDraft: NoteDraft, savedNote: Note) => {
      if (isViewer && lastSaved && textChanged(savedDraft, lastSaved)) {
        setSaveFailure({ status: "failed", httpStatus: 403, retryable: false });
        return;
      }
      useSyncStatus.getState().setWaiting(noteId, 0);
      replacesOtherEdit.current = false;
      editedOffline.current = false;
      // Read before the next render by a session joining once this save lands.
      lastSavedRef.current = savedDraft;
      setLastSaved(savedDraft);
      noteVersionRef.current = savedNote.version;
      if (isViewer) {
        applyServerText(savedNote);
      }
      serverReminderRef.current = savedNote.reminder ?? null;
      setIsSaveStuck(false);
      setSaveFailure(null);
      cacheSavedNote(queryClient, savedNote);
      queryClient.invalidateQueries({
        queryKey: ["notes"],
        predicate: (query) => query.queryKey[1] !== noteId,
      });
      if (!lastSaved || !sameTags(savedDraft.tagIds, lastSaved.tagIds))
        queryClient.invalidateQueries({ queryKey: ["tags"] });
    },
    [applyServerText, isViewer, lastSaved, noteId, queryClient],
  );

  const handleConflict = useCallback(
    (serverNote: Note, canRetry: boolean): NoteDraft | null => {
      const serverWins =
        !canRetry ||
        serverNote.permission === "viewer" ||
        serverNote.state !== "active";

      const split = serverWins ? null : splitOffConflict(serverNote);
      if (split)
        return noteDraftsEqual(split, noteToDraft(serverNote)) ? null : split;

      if (serverWins) {
        applyServerNote(serverNote);
        toast.info(
          translate("noteHooks.noteEditor")("changedElsewhereReloaded"),
          {
            id: conflictToastId,
          },
        );
        return null;
      }

      const isNewer = serverNote.version > (noteVersionRef.current ?? 0);
      const incoming =
        isNewer || !lastSaved ? noteToDraft(serverNote) : lastSaved;
      const base = lastSaved ?? incoming;
      const next = rebaseDraft(draft, base, incoming);
      if (isNewer) rebaseOnto(serverNote);
      if (replacesText(next, base, incoming)) keepOtherEdit();
      return noteDraftsEqual(next, incoming) ? null : next;
    },
    [
      applyServerNote,
      draft,
      keepOtherEdit,
      lastSaved,
      rebaseOnto,
      splitOffConflict,
    ],
  );

  const dirtySince = useRef<number | null>(null);
  const pushDraft = useCallback(() => {
    const isWaitingForCreate = isNew && createWaiters.current.length > 0;
    if (!canSaveDraft || (!hasUnsavedChanges && !isWaitingForCreate)) return;
    dirtySince.current = Date.now();

    if (isNew) {
      // Failures are handled by the create mutation.
      if (createRetryTimer.current === undefined)
        createNewNote().catch(() => {});
      return;
    }

    queue.push(draft);
  }, [canSaveDraft, createNewNote, draft, hasUnsavedChanges, isNew, queue]);

  // A new note is kept on the device until the server has it, so a reload
  // while offline doesn't lose it.
  useEffect(() => {
    if (!isNew || createdNote.current || !canSaveDraft) return;
    const timer = window.setTimeout(
      () => keepNewNote(newNoteId, hasUnsavedChanges ? draft : null),
      300,
    );
    return () => window.clearTimeout(timer);
  }, [isNew, canSaveDraft, hasUnsavedChanges, draft, newNoteId]);

  const save = useCallback(() => {
    if (saveFailure && !saveFailure.retryable) return;
    pushDraft();
  }, [pushDraft, saveFailure]);

  const retrySave = () => {
    setSaveFailure(null);
    pushDraft();
  };

  const flushEdits = async () => {
    live.current.save();
    await queue.settled();
  };

  const flush = useCallback(() => {
    // Offline the outbox keeps the edit for the next visit; a request left
    // waiting here could land later, over an edit made elsewhere meanwhile.
    if (!useSyncStatus.getState().online) return;
    if (isNew) {
      if (canSaveDraft && hasUnsavedChanges && !createdNote.current)
        createNote(createFields(newNoteId, draft)).catch(() => {});
      return;
    }
    if (!canSaveDraft || !hasUnsavedChanges || !lastSaved) return;

    flushNoteUpdate(noteId, {
      ...withoutSessionFields(
        flushUpdate(draft, lastSaved, serverReminderRef.current, { isViewer }),
        collabLive.current,
      ),
      ...(replacesOtherEdit.current ? { replacesOtherEdit: true } : {}),
    });
  }, [
    canSaveDraft,
    draft,
    hasUnsavedChanges,
    isNew,
    isViewer,
    lastSaved,
    newNoteId,
    noteId,
  ]);

  useEffect(() => {
    live.current = {
      buildUpdate: (draftToSend, baseVersion) => ({
        ...withoutSessionFields(
          draftUpdate(draftToSend, serverReminderRef.current, {
            isViewer,
            baseVersion,
          }),
          collabLive.current,
        ),
        ...(replacesOtherEdit.current ? { replacesOtherEdit: true } : {}),
      }),
      onSaved: handleSaved,
      onConflict: (serverNote, _draft, canRetry) =>
        handleConflict(serverNote, canRetry),
      base: () => lastSaved,
      onFailed: (failure) => {
        if (failure.retryable) editedOffline.current = true;
        setIsSaveStuck(failure.retryable);
        setSaveFailure(failure);
      },
      onBusyChange: setIsSavingDraft,
      save,
      retryCreate: () => {
        if (!isNew) return;
        window.clearTimeout(createRetryTimer.current);
        createRetryTimer.current = undefined;
        save();
      },
      flush,
      openHistory: onOpenHistory,
    };
  });

  const ensureNoteIdForAttachmentUpload = useCallback(async () => {
    if (isReadOnly || !canUpload) {
      return null;
    }

    setHasHadFiles(true);
    if (!isNew) {
      return noteId;
    }

    try {
      const newNote = await createNewNote();
      return newNote?.id ?? null;
    } catch (error) {
      if (!isRetryableError(error)) throw error;
      const newNote = await new Promise<Note>((resolve) =>
        createWaiters.current.push(resolve),
      );
      return newNote.id;
    }
  }, [canUpload, createNewNote, isNew, isReadOnly, noteId]);

  useEffect(() => {
    if (!hasUnsavedChanges || !canSaveDraft) {
      dirtySince.current = null;
      return;
    }
    dirtySince.current ??= Date.now();
    const waited = Date.now() - dirtySince.current;
    const timeout = setTimeout(
      save,
      Math.max(0, Math.min(autoSaveDelayMs, longestSaveWaitMs - waited)),
    );

    return () => clearTimeout(timeout);
  }, [canSaveDraft, hasUnsavedChanges, save]);

  // Decided before the next page paints, so the note's card never shows there.
  const discarding = useRef<{ id: string; showCard: () => void } | null>(null);
  useLayoutEffect(
    () => () => {
      const id = blankToDiscard.current();
      if (!id) return;
      discarding.current = { id, showCard: hideCard(id) };
      forgetNote(queryClient, id);
    },
    [queryClient],
  );

  useEffect(() => {
    const retryOnline = () => {
      setIsSaveStuck(false);
      live.current.retryCreate();
    };
    const flush = () => live.current.flush();
    const saveWhenHidden = () => {
      if (document.visibilityState === "hidden") live.current.save();
    };

    window.addEventListener("pagehide", flush);
    window.addEventListener("online", retryOnline);
    document.addEventListener("visibilitychange", saveWhenHidden);

    return () => {
      window.removeEventListener("pagehide", flush);
      window.removeEventListener("online", retryOnline);
      document.removeEventListener("visibilitychange", saveWhenHidden);
      live.current.save();
      // Runs after the session's own cleanup, so its last edits are waited for.
      const leaving = discarding.current;
      if (leaving)
        void discardBlankNote({
          id: leaving.id,
          startTagIds,
          settled: () =>
            Promise.all([queue.settled(), collabClosing.current]).then(() =>
              queue.settled(),
            ),
          hasUnsent: () => !!queue.newestDraft(),
          knownVersion: () => noteVersionRef.current,
          getNote,
          deleteNote: permanentDeleteNote,
        }).finally(async () => {
          await Promise.all([
            queryClient.invalidateQueries({ queryKey: ["notes"] }),
            queryClient.invalidateQueries({ queryKey: ["tags"] }),
          ]);
          leaving.showCard();
        });
      releaseSaveQueue(queueId);
    };
  }, [live, queueId, queue, queryClient, startTagIds]);

  // Closing now would drop the text the retries have not managed to send.
  const unsavedAtRisk = (isSaveStuck || !!saveFailure) && hasUnsavedChanges;
  useEffect(() => {
    if (!unsavedAtRisk) return;

    const warn = (event: BeforeUnloadEvent) => event.preventDefault();
    window.addEventListener("beforeunload", warn);

    return () => window.removeEventListener("beforeunload", warn);
  }, [unsavedAtRisk]);

  const setWaiting = useSyncStatus((st) => st.setWaiting);
  useEffect(() => {
    setWaiting(noteId, isSaveStuck && hasUnsavedChanges ? 1 : 0);
  }, [setWaiting, noteId, isSaveStuck, hasUnsavedChanges]);

  const changeReminder = (
    next: { remindAt: string; recurrence: ReminderRecurrence } | null,
  ) => {
    setReminder(next ? { ...next, version: reminder?.version ?? 0 } : null);
    if (next || !reminder) return;
    const removed = reminder;
    const removedFromId = isNew ? null : noteId;
    toast.success(translate("noteHooks.noteEditor")("reminderRemoved"), {
      undo: () => {
        if (mounted.current) setReminder(removed);
        else if (removedFromId)
          void saveNote(removedFromId, {
            reminder: toReminderInput(removed),
          }).then((outcome) => {
            if (outcome.status === "saved") refreshLists();
            else toast.error(translate("common")("couldNotUndo"));
          });
      },
    });
  };

  return {
    collab,
    noteId,
    isNew,
    /** The id a new note is made with. */
    newNoteId,
    note,
    isLoading,
    noteError,
    refetchNote,
    isOwner,
    isViewer,
    isReadOnly,
    isFrozen,
    isOfflineCopy,
    canUpload,
    title,
    setTitle,
    content,
    setContent,
    isPinned,
    setIsPinned,
    isArchived,
    setIsArchived,
    selectedTagIds,
    setSelectedTagIds,
    background,
    setBackground,
    reminder,
    changeReminder,
    hasUnsavedChanges,
    isBlankNew,
    /** Archiving, trashing or deleting the note: leaving it keeps it. */
    keepOnLeave: () => {
      keepsNote.current = true;
    },
    isSavingDraft,
    isSaveStuck,
    isCollabPending,
    isCollabRejected,
    saveFailure,
    isCreating: createMutation.isPending,
    save,
    retrySave,
    flushEdits,
    applyServerNote,
    ensureNoteIdForAttachmentUpload,
    ensureCreated,
    historyOpen,
    setHistoryOpen,
    titleInputRef,
  };
}
