import { isContentBlank } from "./quill";
import type { NoteDraft } from "./save-queue";
import type { Note } from "./types";

/**
 * No title or text, no pin, background or reminder, and no tag beyond the
 * ones the note started with.
 */
export function isDraftBlank(
  draft: NoteDraft,
  startTagIds: readonly string[],
): boolean {
  return (
    draft.title.trim() === "" &&
    isContentBlank(draft.content) &&
    !draft.isPinned &&
    draft.background === null &&
    draft.reminder === null &&
    draft.tagIds.every((id) => startTagIds.includes(id))
  );
}

/**
 * Nothing besides its text that someone would miss: the note is in the
 * notes list, unpinned, with no reminder, file, share, link, lock or freeze,
 * and no tag beyond the ones it started with.
 */
export function holdsNothingElse(
  note: Note,
  startTagIds: readonly string[],
): boolean {
  return (
    note.state === "active" &&
    note.permission === "owner" &&
    !note.isArchived &&
    !note.isPinned &&
    !note.reminder &&
    !note.attachmentCount &&
    !note.shareIds?.length &&
    !note.publicLink &&
    !note.lock &&
    !note.isFrozen &&
    (note.tagIds ?? []).every((id) => startTagIds.includes(id))
  );
}

/**
 * Deletes a note made on this visit that was left empty, once every save of
 * it has landed. It stays if anything is still waiting to go up, if the
 * server can't be asked, or if the server's copy holds something: a file, a
 * share, or text that came from elsewhere since this device last heard of
 * it. Resolves to whether the note was deleted.
 */
export async function discardBlankNote({
  id,
  startTagIds,
  settled,
  hasUnsent,
  knownVersion,
  getNote,
  deleteNote,
}: {
  id: string;
  startTagIds: readonly string[];
  /** Waits for saves and live edits on their way. */
  settled: () => Promise<unknown>;
  hasUnsent: () => boolean;
  /** The newest version this device saved or was told of. */
  knownVersion: () => number | undefined;
  getNote: (id: string) => Promise<Note>;
  deleteNote: (id: string) => Promise<void>;
}): Promise<boolean> {
  try {
    await settled();
    if (hasUnsent()) return false;
    const server = await getNote(id);
    if (!holdsNothingElse(server, startTagIds)) return false;
    const known = knownVersion();
    const changedElsewhere = known === undefined || server.version > known;
    if (
      changedElsewhere &&
      !(server.title.trim() === "" && isContentBlank(server.content))
    )
      return false;
    await deleteNote(id);
    return true;
  } catch {
    return false;
  }
}
