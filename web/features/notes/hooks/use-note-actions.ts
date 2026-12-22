"use client";

import { useMutation } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useTranslations } from "next-intl";
import { useRef, useState } from "react";
import { toast } from "@/components/ui/toast";
import { canGoBackInApp } from "@/lib/app-history";
import { announceNotesWillChange, burnNoteCardWhenShown } from "@/lib/destroy";
import { queueNoteAction, showNoteAction } from "../action-queue";
import { deleteNote, permanentDeleteNote } from "../api";
import { followCard } from "../card-focus";
import { closeLiveImages } from "../live-hub";
import { type NoteCaret, returnCaretTo } from "../note-caret";
import type { Note } from "../types";
import { useRefreshNotes } from "./use-refresh-notes";

export function useNoteActions({
  noteId,
  note,
  isArchived,
  isOwner,
  save,
  refetchNote,
  setIsArchived,
  readCaret,
  keepOnLeave,
  isNew = false,
  isBlankNew = false,
  ensureCreated,
}: {
  noteId: string;
  note: Note | null;
  /** Whether the note is archived now, as the editor shows it. */
  isArchived: boolean;
  isOwner: boolean;
  save: () => void;
  refetchNote: () => Promise<unknown>;
  setIsArchived: (isArchived: boolean) => void;
  /** Where the caret is in the note, if it has been in it. */
  readCaret: () => NoteCaret | null;
  /** Keeps a note left empty from going when it closes. */
  keepOnLeave: () => void;
  /** A note not made yet: Archive and Delete make it first. */
  isNew?: boolean;
  /** A new note with nothing in it: Archive and Delete just close it. */
  isBlankNew?: boolean;
  /** Makes a new note and resolves once the editor shows it by its id. */
  ensureCreated?: () => Promise<string | null>;
}) {
  const t = useTranslations("noteHooks.noteActions");
  const tc = useTranslations("common");
  const router = useRouter();
  const refreshLists = useRefreshNotes();
  const [confirmPermanentDelete, setConfirmPermanentDelete] = useState(false);
  const [confirmLeaveShare, setConfirmLeaveShare] = useState(false);

  const goBack = () => {
    if (!canGoBackInApp()) {
      // Archived or not as it is now: `note` can be from before an unarchive.
      router.push(
        note?.state === "trashed"
          ? "/trash"
          : isArchived
            ? "/archive"
            : "/notes",
      );
    } else router.back();
  };
  const leave = () => {
    save();
    goBack();
  };

  // Kept on the device and sent when it can: see action-queue.ts.
  const queue = queueNoteAction;

  /**
   * Runs [act] on the note, making a new one first so it goes as a saved one
   * does (and Undo brings it back). One with nothing in it is just closed.
   */
  const making = useRef(false);
  const onMadeNote = (act: () => void, failed: () => void) => {
    if (!isNew || !ensureCreated) return act();
    if (isBlankNew) return leave();
    if (making.current) return;
    making.current = true;
    // [act] is from this render, but its mutation runs with the options of
    // the render that shows the made note, by its id.
    ensureCreated()
      .then((id) => {
        if (id) act();
      }, failed)
      .finally(() => {
        making.current = false;
      });
  };

  const setArchived = (archived: boolean) =>
    queue({ kind: "archive", noteIds: [noteId], isArchived: archived }).outcome;

  const archiveMutation = useMutation({
    mutationFn: () => {
      keepOnLeave();
      return setArchived(true);
    },
    onSuccess: () => {
      refreshLists();
      leave();
      toast.success(t("archived"), {
        undo: () =>
          setArchived(false).then(refreshLists, () =>
            toast.error(tc("couldNotUndo")),
          ),
      });
    },
    onError: () =>
      toast.error(t("archiveFailed"), {
        retry: () => archiveMutation.mutate(),
      }),
  });

  const unarchiveMutation = useMutation({
    mutationFn: () => setArchived(false),
    onSuccess: async () => {
      refreshLists();
      setIsArchived(false);
      await refetchNote();
      toast.success(t("unarchived"), {
        undo: async () => {
          await setArchived(true).catch(() => toast.error(tc("couldNotUndo")));
          setIsArchived(true);
          refreshLists();
          refetchNote();
        },
      });
    },
    onError: () =>
      toast.error(t("unarchiveFailed"), {
        retry: () => unarchiveMutation.mutate(),
      }),
  });

  /**
   * The note closes at once; its card burns away in the list it went back
   * to, and the cards after it move up. [send] starts before the burn, so a
   * reload or a closed tab during it doesn't lose it.
   */
  const closeBurnThen = async (
    send: () => { show: () => void; done: Promise<unknown> },
    close: () => void,
  ) => {
    // Its live images stop now, not once the card has burnt away.
    closeLiveImages(noteId);
    // Closing saves the note's last edits first, which [send] waits for.
    close();
    const sending = send();
    // Read here: a failure shows once the card has burnt, not before.
    const failure = sending.done.then(
      () => null,
      (error: unknown) => ({ error }),
    );
    const burn = await burnNoteCardWhenShown(noteId);
    await burn.done;
    announceNotesWillChange();
    sending.show();
    const failed = await failure;
    if (failed) {
      burn.restore();
      throw failed.error;
    }
    return sending.done;
  };

  const trashMutation = useMutation({
    mutationFn: () =>
      closeBurnThen(() => {
        const queued = queue(
          { kind: "trash", noteIds: [noteId] },
          // The lists keep the card until it has burnt away.
          { hidden: true },
        );
        return {
          show: () => showNoteAction(queued.id),
          done: queued.outcome,
        };
      }, leave),
    onMutate: () => {
      keepOnLeave();
      setConfirmLeaveShare(false);
      // Read before the note closes, for Undo to bring it back.
      return { caret: readCaret() };
    },
    onSuccess: (_, __, context) => {
      refreshLists();
      if (isOwner)
        toast.success(t("movedToTrash"), {
          // Undo opens the note again, the caret where it was.
          undo: () =>
            queue({ kind: "restore", noteIds: [noteId] }).outcome.then(
              () => {
                refreshLists();
                if (context?.caret) returnCaretTo(noteId, context.caret);
                router.push(`/notes/${noteId}`);
              },
              () => toast.error(tc("couldNotUndo")),
            ),
        });
      else toast.success(t("removedFromYours"));
    },
    onError: () => {
      toast.error(isOwner ? t("trashFailed") : t("removeFailed"), {
        retry: () => trashMutation.mutate(),
      });
    },
  });

  const restoreMutation = useMutation({
    mutationFn: () => queue({ kind: "restore", noteIds: [noteId] }).outcome,
    onSuccess: async () => {
      const trashedAt = note?.stateChangedAt;
      refreshLists();
      await refetchNote();
      toast.success(t("restored"), {
        undo: async () => {
          await deleteNote(noteId, trashedAt).catch(() =>
            toast.error(tc("couldNotUndo")),
          );
          refreshLists();
          refetchNote();
        },
        // Goes to the list the note is kept in, which scrolls to its card.
        action: {
          label: t("followIt"),
          onClick: () => {
            save();
            followCard(noteId);
            router.push(isArchived ? "/archive" : "/notes");
          },
        },
      });
    },
    onError: () =>
      toast.error(t("restoreFailed"), {
        retry: () => restoreMutation.mutate(),
      }),
  });

  const permanentDeleteMutation = useMutation({
    mutationFn: () =>
      closeBurnThen(
        () => ({ show: () => {}, done: permanentDeleteNote(noteId) }),
        goBack,
      ),
    onMutate: () => {
      keepOnLeave();
      setConfirmPermanentDelete(false);
    },
    onSuccess: () => {
      refreshLists();
      toast.success(t("permanentlyDeleted"));
    },
    onError: () => {
      toast.error(t("deleteFailed"), {
        retry: () => permanentDeleteMutation.mutate(),
      });
    },
  });

  return {
    goBack,
    archive: () =>
      onMadeNote(
        () => archiveMutation.mutate(),
        () => toast.error(t("archiveFailed")),
      ),
    unarchive: () => unarchiveMutation.mutate(),
    trash: () =>
      onMadeNote(
        () => (isOwner ? trashMutation.mutate() : setConfirmLeaveShare(true)),
        () => toast.error(t("trashFailed")),
      ),
    leaveShare: () => trashMutation.mutate(),
    isLeavingShare: trashMutation.isPending,
    restore: () => restoreMutation.mutate(),
    isRestoring: restoreMutation.isPending,
    deletePermanently: () => permanentDeleteMutation.mutate(),
    isDeletingPermanently: permanentDeleteMutation.isPending,
    confirmPermanentDelete,
    setConfirmPermanentDelete,
    confirmLeaveShare,
    setConfirmLeaveShare,
  };
}
