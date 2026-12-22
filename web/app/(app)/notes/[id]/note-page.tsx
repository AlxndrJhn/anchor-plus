"use client";

import { useQuery, useQueryClient } from "@tanstack/react-query";
import { HTTPError } from "ky";
import {
  useParams,
  usePathname,
  useRouter,
  useSearchParams,
} from "next/navigation";
import { useTranslations } from "next-intl";
import { useContext, useEffect, useMemo, useRef, useState } from "react";
import { flushSync } from "react-dom";
import { ConfirmationDialog } from "@/components/ui/confirmation-dialog";
import { toast } from "@/components/ui/toast";
import { useAuth } from "@/features/auth";
import {
  defineContextKey,
  useCommands,
  useContextKey,
} from "@/features/keybindings";
import {
  deletionDate,
  EditorSkeleton,
  getNoteAttachments,
  getNoteShares,
  HistoryView,
  type Note,
  NoteEditorContent,
  NoteEditorHeader,
  NoteLoadFailed,
  NoteUnavailable,
  ReadOnlyBar,
  type SaveState,
  ShareDialog,
  useChecklistActions,
  useEditorChrome,
  useNoteActions,
  useNoteEditor,
} from "@/features/notes";
import { queueNewTag, queueNoteAction } from "@/features/notes/action-queue";
import { copyNote } from "@/features/notes/api";
import {
  forgetOpenedByKey,
  noteLeft,
  wasOpenedByKey,
} from "@/features/notes/card-focus";
import type { RichTextEditorHandle } from "@/features/notes/components/editor";
import { isOnChecklistItem } from "@/features/notes/components/editor/use-checklist-boxes";
import { LockDialog } from "@/features/notes/components/lock/lock-dialog";
import { LockGate } from "@/features/notes/components/lock/lock-gate";
import type { PictureActions } from "@/features/notes/components/note-editor";
import { useApplyFreeze } from "@/features/notes/hooks/use-note-freeze";
import {
  useApplyLock,
  useUnlockedIds,
} from "@/features/notes/hooks/use-note-lock";
import { useRefreshNotes } from "@/features/notes/hooks/use-refresh-notes";
import {
  clampCaret,
  hasReturnCaret,
  type NoteCaret,
  takeReturnCaret,
} from "@/features/notes/note-caret";
import { isLockHidden, useUnlockedNotes } from "@/features/notes/note-lock";
import { NotePaneHidden } from "@/features/notes/note-pane";
import { holdsNothingToCopy, sendNote } from "@/features/notes/note-text";
import { printNotes } from "@/features/notes/print";
import { parseStoredContent } from "@/features/notes/quill";
import { checkboxesAction } from "@/features/notes/quill-checklist";
import { hasTitle } from "@/features/notes/title";
import type { NoteAttachment } from "@/features/notes/types";
import { nextTagColor, type Tag, useTags } from "@/features/tags";
import { useDelayedFlag } from "@/lib/hooks/use-delayed-flag";
import { useDocumentTitle } from "@/lib/hooks/use-document-title";
import { hasOverlay, isTypingTarget } from "@/lib/hooks/use-shortcuts";
import { swapView } from "@/lib/morph";
import { useSearchHits } from "@/lib/search-hits";
import { cn } from "@/lib/utils";

// Ctrl+Enter on a checklist item ticks it rather than closing the note.
defineContextKey("checklistItem", isOnChecklistItem);

export default function NoteEditorPage() {
  const params = useParams();
  const pathname = usePathname();
  // After a create in place, params.id stays "new"; the address has the id.
  const routeId = pathname.startsWith("/notes/")
    ? decodeURIComponent(pathname.slice("/notes/".length))
    : (params.id as string);
  const [newVisit, setNewVisit] = useState(0);
  const [createdHere, setCreatedHere] = useState<string | null>(null);
  const [seenPath, setSeenPath] = useState(pathname);
  if (pathname !== seenPath) {
    setSeenPath(pathname);
    if (pathname === "/notes/new") setNewVisit((visit) => visit + 1);
    if (createdHere && pathname !== `/notes/${createdHere}`)
      setCreatedHere(null);
  }
  const editsInPlace = routeId === "new" || routeId === createdHere;
  return (
    <NoteEditor
      key={editsInPlace ? `new-${newVisit}` : routeId}
      routeId={routeId}
      onCreated={setCreatedHere}
    />
  );
}

function NoteEditor({
  routeId,
  onCreated,
}: {
  routeId: string;
  onCreated: (id: string) => void;
}) {
  const t = useTranslations("notes.notePage");
  const tc = useTranslations("common");
  const { user } = useAuth();
  const queryClient = useQueryClient();
  const router = useRouter();
  const pageRef = useRef<HTMLDivElement>(null);
  const editorTop = useRef(0);
  const editor = useNoteEditor({
    routeId,
    onCreated,
    onOpenHistory: () => showHistory(true),
  });
  const {
    noteId,
    isNew,
    note,
    isLoading,
    isOwner,
    isViewer,
    saveFailure,
    save,
  } = editor;
  const contentEditorRef = useRef<RichTextEditorHandle | null>(null);
  const checklist = useChecklistActions(noteId, contentEditorRef);
  const pictureActions = useRef<PictureActions | null>(null);
  // The field the caret was last in, which a menu or button may since have
  // taken focus from.
  const caretField = useRef<NoteCaret["field"] | null>(null);
  const readCaret = (): NoteCaret | null => {
    if (caretField.current === "title") {
      const input = editor.titleInputRef.current;
      if (!input) return null;
      const start = input.selectionStart ?? input.value.length;
      const end = input.selectionEnd ?? start;
      return { field: "title", index: start, length: end - start };
    }
    if (caretField.current === "content") {
      const caret = contentEditorRef.current?.getCaret();
      return caret ? { field: "content", ...caret } : null;
    }
    return null;
  };
  const actions = useNoteActions({
    noteId,
    note,
    isArchived: editor.isArchived,
    isOwner,
    save,
    refetchNote: editor.refetchNote,
    setIsArchived: editor.setIsArchived,
    readCaret,
    keepOnLeave: editor.keepOnLeave,
    isNew,
    isBlankNew: editor.isBlankNew,
    ensureCreated: editor.ensureCreated,
  });
  // A locked note shows its lock screen until it is unlocked this session.
  const unlockedIds = useUnlockedIds();
  const lockedOut = !isNew && !!note && isLockHidden(note, unlockedIds);
  const lock = note?.lock ?? null;
  const applyLock = useApplyLock();
  const applyFreeze = useApplyFreeze();
  const [lockDialogOpen, setLockDialogOpen] = useState(false);
  const { articleRef, scrollRef } = useEditorChrome({
    noteId,
    // The editor mounts once the note is unlocked.
    isLoading: isLoading || lockedOut,
    isNew,
    contentEditorRef,
  });
  const [shareDialogOpen, setShareDialogOpen] = useState(false);
  const [previewBackground, setPreviewBackground] = useState<
    string | null | false
  >(false);
  const [nudge, setNudge] = useState(0);
  const checkboxes = useMemo(
    () => checkboxesAction(parseStoredContent(editor.content)),
    [editor.content],
  );

  const {
    data: allTags = [],
    isLoading: tagsLoading,
    isLoadingError: tagsLoadFailed,
    isFetching: tagsFetching,
    refetch: refetchTags,
  } = useTags();
  const shareCount = note?.shareIds?.length ?? 0;
  const { data: shares = [] } = useQuery({
    queryKey: ["note-shares", noteId],
    queryFn: () => getNoteShares(noteId),
    enabled: !isNew && isOwner && shareCount > 0,
  });
  const { data: files } = useQuery({
    queryKey: ["attachments", noteId],
    queryFn: () => getNoteAttachments(noteId),
    enabled: !isNew,
  });
  const nothingToCopy = holdsNothingToCopy(
    editor.title,
    editor.content,
    files?.length ?? note?.attachmentCount ?? 0,
  );

  // Usable at once, offline too; the server gets it when it can.
  const createNewTag = (name: string) => {
    const made = queueNewTag(name, nextTagColor(allTags.length));
    made.outcome.catch(() => toast.error(t("couldNotCreateTag")));
    return Promise.resolve<Tag>(made.tag);
  };

  const showHistory = (open: boolean) => {
    if (open === editor.historyOpen) return;
    const scroll = scrollRef.current;
    if (open) editorTop.current = scroll?.scrollTop ?? 0;
    const swap = () => {
      flushSync(() => editor.setHistoryOpen(open));
      if (!open && scroll) scroll.scrollTop = editorTop.current;
    };
    const page = pageRef.current;
    if (!page) return swap();
    swapView(
      page,
      swap,
      open
        ? { into: ".hs-paper", side: ".hs-side" }
        : { from: ".hs-paper", grow: ".note" },
    );
  };
  const openHistory = () => {
    save();
    showHistory(true);
  };
  const closeHistory = () => {
    showHistory(false);
    document
      .querySelector<HTMLElement>(
        `.ed-head [aria-label="${tc("more")}"], .ed-head [aria-label="${t("versionHistory")}"]`,
      )
      ?.focus({ preventScroll: true });
  };

  const leave = () => {
    save();
    actions.goBack();
  };
  // A locked note pins without being opened: the editor isn't there to save.
  const refreshNotes = useRefreshNotes();
  const togglePinLocked = async (pin = !note?.isPinned, undoable = true) => {
    try {
      // Kept on the device and sent when it can: see action-queue.ts.
      await queueNoteAction({ kind: "pin", noteIds: [noteId], isPinned: pin })
        .outcome;
    } catch {
      toast.error(pin ? t("couldNotPin") : t("couldNotUnpin"));
      return;
    }
    await Promise.all([editor.refetchNote(), refreshNotes()]);
    if (undoable)
      toast.success(pin ? t("pinned") : t("unpinned"), {
        undo: () => void togglePinLocked(!pin, false),
      });
  };
  const leaveRef = useRef(leave);
  leaveRef.current = leave;
  const trashedNote = note?.state === "trashed";
  // A frozen note still pins and archives; it can't be trashed. A new note
  // does all three, as its bar offers them.
  const canEditNote = !trashedNote && (!editor.isReadOnly || editor.isFrozen);
  const canTrash = !trashedNote && !(editor.isFrozen && isOwner);
  useDocumentTitle(
    hasTitle(editor.title)
      ? editor.title.trim()
      : isNew
        ? t("newNote")
        : isLoading
          ? t("note")
          : t("untitled"),
  );
  // I, as in Vim, goes back into the text, where the caret was.
  const resumeTyping = () => {
    if (editor.isReadOnly) return;
    if (caretField.current === "title") {
      editor.titleInputRef.current?.focus();
      return;
    }
    const caret = contentEditorRef.current?.getCaret();
    if (caret)
      contentEditorRef.current?.setSelection(caret.index, caret.length);
    else document.querySelector<HTMLElement>(".ed .ql-editor")?.focus();
  };
  const paneHidden = useContext(NotePaneHidden);
  // Google Keep's keys while no text field has focus, and Ctrl+Enter
  // (before Quill, which takes every Enter) from anywhere.
  const keysOn = !editor.historyOpen && !paneHidden;
  useContextKey("noteOpen", keysOn);
  useCommands(
    lockedOut
      ? {
          "note.close": () => leaveRef.current(),
          "note.toggleArchive": () => {
            if (!canEditNote || editor.isArchived) return false;
            actions.archive();
          },
          "note.togglePin": () => {
            if (!canEditNote || editor.isArchived) return false;
            togglePinLocked();
          },
        }
      : {
          "note.close": () => leaveRef.current(),
          "note.toggleArchive": () => {
            if (editor.isArchived) actions.unarchive();
            else if (canEditNote) actions.archive();
            else return false;
          },
          "note.trash": () => {
            if (!canTrash) return false;
            actions.trash();
          },
          "note.togglePin": () => {
            if (!canEditNote) return false;
            editor.setIsPinned((was) => !was);
          },
          "note.editText": resumeTyping,
        },
    keysOn,
  );
  // Esc first leaves the text field.
  useEffect(() => {
    if (editor.historyOpen || paneHidden) return;
    let overlayAtPress = false;
    const capture = () => {
      overlayAtPress = hasOverlay();
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.defaultPrevented || e.isComposing) return;
      // Esc while typing leaves the text field, as Vim leaves insert mode;
      // the next Esc closes the note. An open menu or dialog takes it first.
      if (
        e.key === "Escape" &&
        !overlayAtPress &&
        !e.ctrlKey &&
        !e.metaKey &&
        !e.altKey &&
        isTypingTarget(e.target)
      ) {
        e.preventDefault();
        (e.target as HTMLElement).blur();
      }
    };
    window.addEventListener("keydown", capture, true);
    window.addEventListener("keydown", onKey);
    return () => {
      window.removeEventListener("keydown", capture, true);
      window.removeEventListener("keydown", onKey);
    };
  }, [editor.historyOpen, paneHidden]);

  // A new note opens with the caret in its text, ready to type ("New list",
  // the L key, starts a checklist there).
  const searchParams = useSearchParams();
  // Opened from search results: mark the term in the note.
  useSearchHits(articleRef, searchParams.get("hl"), !isLoading && !lockedOut);
  const startsList = searchParams.get("list") === "1";
  useEffect(() => {
    if (!isNew) return;
    let frame = 0;
    let tries = 0;
    const start = () => {
      if (!document.querySelector(".ed .ql-editor")) {
        if (++tries < 120) frame = requestAnimationFrame(start);
        return;
      }
      const editor = contentEditorRef.current;
      if (startsList) editor?.startList("unchecked");
      else editor?.setSelection(0, 0);
    };
    frame = requestAnimationFrame(start);
    return () => cancelAnimationFrame(frame);
  }, [isNew, startsList]);

  const editorShown = !isNew && !isLoading && !lockedOut && !!note;
  // Its card takes focus again when the list comes back.
  // A new note's card has the id it will be made with.
  const cardId = isNew ? editor.newNoteId : noteId;
  useEffect(() => () => noteLeft(cardId), [cardId]);
  // Opened from its card with Enter: straight into the text, where typing
  // goes, without moving the page (a search may have scrolled to a hit).
  useEffect(() => {
    if (!editorShown || !wasOpenedByKey(noteId) || hasReturnCaret(noteId))
      return;
    let frame = 0;
    let tries = 0;
    const place = () => {
      const text = document.querySelector<HTMLElement>(".ed .ql-editor");
      if (!text) {
        if (++tries < 120) frame = requestAnimationFrame(place);
        return;
      }
      // Forgotten only once placed: an effect run that was cut short keeps it.
      forgetOpenedByKey();
      const isIdle =
        !document.activeElement || document.activeElement === document.body;
      if (text.isContentEditable && isIdle) text.focus({ preventScroll: true });
    };
    frame = requestAnimationFrame(place);
    return () => cancelAnimationFrame(frame);
  }, [editorShown, noteId]);

  // Back from an undone trash: the caret goes where it was.
  useEffect(() => {
    if (!editorShown || !hasReturnCaret(noteId)) return;
    let frame = 0;
    let tries = 0;
    const place = () => {
      if (!document.querySelector(".ed .ql-editor")) {
        if (++tries < 120) frame = requestAnimationFrame(place);
        return;
      }
      // Taken only once placed: an effect run that was cut short leaves it.
      const caret = takeReturnCaret(noteId);
      if (!caret) return;
      if (caret.field === "content") {
        contentEditorRef.current?.setSelection(caret.index, caret.length);
        return;
      }
      const input = editor.titleInputRef.current;
      if (!input) return;
      const { index, length } = clampCaret(caret, input.value.length);
      input.focus();
      input.setSelectionRange(index, index + length);
    };
    frame = requestAnimationFrame(place);
    return () => cancelAnimationFrame(frame);
  }, [editorShown, noteId, editor.titleInputRef]);

  const showSkeleton = useDelayedFlag(isLoading && !isNew);
  if (isLoading && !isNew) return showSkeleton ? <EditorSkeleton /> : null;
  if (!isNew && !note && editor.noteError)
    return isGoneError(editor.noteError) ? (
      <NoteUnavailable />
    ) : (
      <NoteLoadFailed onRetry={() => editor.refetchNote()} />
    );

  if (lockedOut && note?.lock) {
    const canPinLocked = canEditNote && !editor.isArchived;
    return (
      <LockGate
        note={{ ...note, lock: note.lock }}
        onBack={leave}
        onArchive={canPinLocked ? actions.archive : undefined}
        onTogglePin={canPinLocked ? () => togglePinLocked() : undefined}
      />
    );
  }

  const lockNote = async (kind: NonNullable<Note["lock"]>) => {
    // Locked by this person here, so it stays open.
    useUnlockedNotes.getState().unlock(noteId);
    await applyLock([{ id: noteId, lock }], kind);
    toast.success(lock ? t("lockChanged") : t("locked"));
  };
  const removeLock = () => {
    const was = lock;
    applyLock([{ id: noteId, lock: was }], null).then(
      () =>
        toast.success(t("lockRemoved"), {
          undo: () =>
            void applyLock([{ id: noteId, lock: null }], was).catch(() =>
              toast.error(tc("couldNotUndo")),
            ),
        }),
      () =>
        toast.error(
          navigator.onLine ? t("couldNotRemoveLock") : t("removeLockOffline"),
          { retry: removeLock },
        ),
    );
  };

  const freeze = (isFrozen: boolean) =>
    (isFrozen ? editor.flushEdits() : Promise.resolve())
      .then(() => applyFreeze([noteId], isFrozen))
      .then(
        () =>
          toast.success(isFrozen ? t("frozen") : t("unfrozen"), {
            undo: () =>
              void applyFreeze([noteId], !isFrozen).catch(() =>
                toast.error(tc("couldNotUndo")),
              ),
          }),
        () =>
          toast.error(
            navigator.onLine
              ? isFrozen
                ? t("couldNotFreeze")
                : t("couldNotUnfreeze")
              : isFrozen
                ? t("freezeOffline")
                : t("unfreezeOffline"),
            { retry: () => freeze(isFrozen) },
          ),
      );

  const trashed = note?.state === "trashed";
  const saveRefused =
    saveFailure?.httpStatus === 403 || saveFailure?.httpStatus === 404;
  const readOnly = editor.isReadOnly || saveRefused;
  const canSetReminder = !trashed && !saveRefused;
  const saveState: SaveState =
    saveFailure && !saveFailure.retryable && !saveRefused
      ? "failed"
      : editor.isCollabRejected
        ? "unsaved"
        : editor.isSaveStuck
          ? "offline"
          : isNew && !editor.isCreating
            ? "new"
            : editor.isSavingDraft ||
                editor.isCreating ||
                editor.hasUnsavedChanges ||
                editor.isCollabPending
              ? "saving"
              : "saved";

  const readOnlyBar = editor.isOfflineCopy ? (
    <ReadOnlyBar kind="offline" nudge={nudge} />
  ) : trashed ? (
    <ReadOnlyBar
      kind="trash"
      nudge={nudge}
      deletesOn={deletionDate(note as Note)}
      restoring={actions.isRestoring}
      onRestore={actions.restore}
      onDelete={() => actions.setConfirmPermanentDelete(true)}
    />
  ) : saveRefused ? (
    <ReadOnlyBar kind="refused" nudge={nudge} />
  ) : editor.isFrozen ? (
    <ReadOnlyBar
      kind="frozen"
      nudge={nudge}
      onUnfreeze={isOwner ? () => freeze(false) : undefined}
    />
  ) : isViewer && note?.sharedBy ? (
    <ReadOnlyBar kind="view" nudge={nudge} sharedBy={note.sharedBy} />
  ) : editor.isArchived ? (
    <ReadOnlyBar kind="archived" onUnarchive={actions.unarchive} />
  ) : null;

  return (
    <div ref={pageRef} className="pg-editor">
      <article
        ref={articleRef}
        className={cn("note ed", readOnly && "ro")}
        data-note={
          (previewBackground === false
            ? editor.background
            : previewBackground) ?? ""
        }
        data-blank={editor.isBlankNew ? "" : undefined}
        aria-label={t("note")}
        onFocus={(e) => {
          if (e.target === editor.titleInputRef.current)
            caretField.current = "title";
          else if (e.target.closest(".ql-editor"))
            caretField.current = "content";
        }}
      >
        {editor.historyOpen && !isNew && (
          <HistoryView
            noteId={noteId}
            note={note ?? null}
            title={editor.title}
            content={editor.content}
            currentUserId={user?.id ?? null}
            saving={editor.isSavingDraft || editor.hasUnsavedChanges}
            onClose={closeHistory}
            onRestored={(restored: Note) => editor.applyServerNote(restored)}
            flushEdits={editor.flushEdits}
          />
        )}
        <div
          ref={scrollRef}
          className="ed-scroll scrollbar-slim"
          hidden={editor.historyOpen && !isNew}
        >
          <NoteEditorHeader
            saveState={trashed || saveRefused ? "new" : saveState}
            onRetrySave={editor.retrySave}
            onBack={leave}
            trashed={trashed}
            readOnly={readOnly}
            saved={!isNew && !saveRefused}
            isNew={isNew && !saveRefused}
            isOwner={isOwner}
            canViewHistory={!isViewer}
            canSetReminder={canSetReminder}
            isPinned={editor.isPinned}
            isArchived={editor.isArchived}
            background={editor.background}
            reminder={editor.reminder}
            sharedWithCount={shareCount}
            onTogglePin={() => editor.setIsPinned((was) => !was)}
            onBackground={editor.setBackground}
            onPreviewBackground={setPreviewBackground}
            onReminder={editor.changeReminder}
            onShare={() => setShareDialogOpen(true)}
            onHistory={openHistory}
            lock={lock}
            onLock={() => setLockDialogOpen(true)}
            onRemoveLock={removeLock}
            frozen={editor.isFrozen}
            onToggleFreeze={
              isOwner && !trashed && !editor.isOfflineCopy
                ? () => freeze(!editor.isFrozen)
                : undefined
            }
            onSend={async () => {
              try {
                const sent = await sendNote(editor.title, editor.content);
                if (sent === "copied") toast.success(t("copiedAsText"));
              } catch {
                toast.error(t("couldNotSend"));
              }
            }}
            onPrint={() => {
              const files = queryClient.getQueryData<NoteAttachment[]>([
                "attachments",
                noteId,
              ]);
              printNotes([
                {
                  id: noteId,
                  title: editor.title,
                  content: editor.content,
                  pictureIds: files
                    ?.filter((a) => a.type === "image")
                    .sort((a, b) => a.position - b.position)
                    .map((a) => a.id),
                  imagePreviewIds: note?.imagePreviewIds,
                  attachmentCount: isNew ? 0 : note?.attachmentCount,
                  locked: lockedOut,
                },
              ]).catch(() => toast.error(t("couldNotPrint")));
            }}
            onCopy={
              isNew || trashed || nothingToCopy
                ? undefined
                : async () => {
                    try {
                      await editor.flushEdits();
                      const copy = await copyNote(noteId);
                      queryClient.invalidateQueries({ queryKey: ["notes"] });
                      queryClient.invalidateQueries({ queryKey: ["tags"] });
                      toast.success(t("copyMade"), {
                        action: {
                          label: t("open"),
                          onClick: () => router.push(`/notes/${copy.id}`),
                        },
                      });
                    } catch {
                      toast.error(
                        navigator.onLine ? t("couldNotCopy") : t("copyOffline"),
                      );
                    }
                  }
            }
            onArchive={actions.archive}
            onUnarchive={actions.unarchive}
            onTrash={actions.trash}
            // Offered on an empty note too, so it doesn't pop in with the
            // first word; there it starts a checklist.
            checkboxes={checkboxes ?? "show"}
            onCheckboxes={() =>
              checkboxes === "show"
                ? contentEditorRef.current?.showCheckboxes()
                : checkboxes === "hide"
                  ? contentEditorRef.current?.hideCheckboxes()
                  : contentEditorRef.current?.startList("unchecked")
            }
            checklist={readOnly ? undefined : checklist}
            {...(editor.canUpload && !readOnly
              ? {
                  onAddImage: () => pictureActions.current?.pickPictures(),
                  onTakePicture: () =>
                    pictureActions.current?.takePictures(false),
                  onTakeSeveral: () =>
                    pictureActions.current?.takePictures(true),
                }
              : {})}
          />
          <NoteEditorContent
            noteId={!isNew ? noteId : undefined}
            isNew={isNew}
            readOnly={readOnly}
            tagsLocked={trashed || saveRefused}
            canSetReminder={canSetReminder}
            readOnlyBar={readOnlyBar}
            title={editor.title}
            content={editor.content}
            updatedAt={note?.updatedAt}
            sharedBy={note?.sharedBy ?? null}
            sharedWith={shares.map((sh) => sh.sharedWithUser)}
            publicLink={note?.publicLink}
            tagIds={editor.selectedTagIds}
            allTags={allTags}
            tagsLoading={tagsLoading}
            tagsLoadFailed={tagsLoadFailed}
            tagsRetrying={tagsFetching}
            onRetryTags={() => void refetchTags()}
            reminder={editor.reminder}
            canUpload={editor.canUpload && !readOnly}
            isOwner={isOwner}
            currentUserId={user?.id ?? null}
            titleInputRef={editor.titleInputRef}
            contentEditorRef={contentEditorRef}
            onEnsureNoteIdForAttachmentUpload={
              editor.ensureNoteIdForAttachmentUpload
            }
            onTitleChange={editor.setTitle}
            onContentChange={editor.setContent}
            collab={editor.collab}
            onTagsChange={editor.setSelectedTagIds}
            onCreateTag={createNewTag}
            onReminder={editor.changeReminder}
            onReadOnlyAttempt={() => setNudge((n) => n + 1)}
            pictureActionsRef={pictureActions}
          />
        </div>
      </article>

      <ConfirmationDialog
        open={actions.confirmPermanentDelete}
        onOpenChange={actions.setConfirmPermanentDelete}
        title={t("deleteForeverTitle")}
        description={t("deleteForeverDescription")}
        confirmLabel={t("deleteForever")}
        busyLabel={t("deleting")}
        isPending={actions.isDeletingPermanently}
        onConfirm={actions.deletePermanently}
      />
      <ConfirmationDialog
        open={actions.confirmLeaveShare}
        onOpenChange={actions.setConfirmLeaveShare}
        title={t("leaveShareTitle")}
        description={t("leaveShareDescription")}
        confirmLabel={tc("remove")}
        busyLabel={t("removing")}
        isPending={actions.isLeavingShare}
        onConfirm={actions.leaveShare}
      />
      {!isNew && (
        <LockDialog
          open={lockDialogOpen}
          onOpenChange={setLockDialogOpen}
          current={lock}
          onLock={lockNote}
        />
      )}
      {!isNew && (
        <ShareDialog
          open={shareDialogOpen}
          onOpenChange={setShareDialogOpen}
          noteId={noteId}
          title={editor.title}
        />
      )}
    </div>
  );
}

const isGoneError = (error: unknown) =>
  error instanceof HTTPError &&
  (error.response.status === 404 || error.response.status === 403);
