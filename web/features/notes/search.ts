import { hasSearchTerm } from "@/lib/search-pattern";
import { deltaToFullPlainText } from "./quill";
import type { Note } from "./types";

const searchTextByNote = new WeakMap<Note, string>();

function searchTextOf(note: Note) {
  let text = searchTextByNote.get(note);
  if (text === undefined) {
    text =
      `${note.title}\n${deltaToFullPlainText(note.content)}\n${note.pictureText ?? ""}`.toLowerCase();
    searchTextByNote.set(note, text);
  }
  return text;
}

/** Looks up a tag's name by its id; undefined for a tag that's gone. */
export type TagNameOf = (tagId: string) => string | undefined;

/**
 * Whether a note's title, text, pictures or tag names have the (trimmed)
 * term, in any case and with or without accents. Tag names match as
 * "#name", so "#wo" finds notes tagged "Work". They're looked up on each
 * search rather than kept with the note, so a renamed tag is found by its
 * new name. Locked notes too: a lock only keeps a note's text off the screen
 * until it's opened, it isn't a secret store.
 */
export function matchesSearch(note: Note, term: string, tagNameOf?: TagNameOf) {
  if (!term) return true;
  if (hasSearchTerm(searchTextOf(note), term)) return true;
  if (!tagNameOf || !note.tagIds?.length) return false;
  return note.tagIds.some((id) => {
    const name = tagNameOf(id);
    return name !== undefined && hasSearchTerm(`#${name}`, term);
  });
}
