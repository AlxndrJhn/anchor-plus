import type { Tag } from "@/features/tags/types";
import type { Note } from "./types";

// What the notes lists look like with the actions still waiting to reach the
// server already done, so a card trashed, pinned or archived offline stays
// that way through a reload or a refetch until the server agrees.

export type NoteAction =
  | { kind: "trash"; noteIds: string[] }
  | { kind: "restore"; noteIds: string[] }
  | { kind: "pin"; noteIds: string[]; isPinned: boolean }
  | { kind: "archive"; noteIds: string[]; isArchived: boolean }
  | { kind: "createTag"; tag: { id: string; name: string; color?: string } };

/** A note's state once every waiting action on it is done. */
export interface NoteFate {
  state?: Note["state"];
  isPinned?: boolean;
  isArchived?: boolean;
}

export function noteIdsOf(action: NoteAction): string[] {
  return action.kind === "createTag" ? [] : action.noteIds;
}

export function fatesOf(actions: readonly NoteAction[]): Map<string, NoteFate> {
  const fates = new Map<string, NoteFate>();
  for (const action of actions) {
    for (const id of noteIdsOf(action)) {
      const fate = fates.get(id) ?? {};
      switch (action.kind) {
        case "trash":
          fate.state = "trashed";
          break;
        case "restore":
          fate.state = "active";
          break;
        case "pin":
          fate.isPinned = action.isPinned;
          break;
        case "archive":
          fate.isArchived = action.isArchived;
          break;
      }
      fates.set(id, fate);
    }
  }
  return fates;
}

const withFate = (note: Note, fate: NoteFate): Note => ({ ...note, ...fate });

function sameFate(note: Note, fate: NoteFate) {
  return (
    (fate.state === undefined || note.state === fate.state) &&
    (fate.isPinned === undefined || note.isPinned === fate.isPinned) &&
    (fate.isArchived === undefined || note.isArchived === fate.isArchived)
  );
}

/** Which notes a list query holds, from its key: see queries.ts. */
function listRule(key: readonly unknown[]): (note: Note) => boolean {
  const scope = key[1];
  if (scope === "trashed") return (n) => n.state === "trashed";
  if (scope === "archived") return (n) => n.state !== "trashed" && n.isArchived;
  const tagId = typeof scope === "string" ? scope : null;
  return (n) =>
    n.state !== "trashed" &&
    !n.isArchived &&
    (!tagId || !!n.tagIds?.includes(tagId));
}

/**
 * [data] of the notes query [key] with [fates] applied: cards leave the
 * lists they no longer belong in and join the ones they now do, from
 * [known]. Returns [data] itself when nothing changes.
 */
export function overlayNotes(
  key: readonly unknown[],
  data: unknown,
  fates: ReadonlyMap<string, NoteFate>,
  known: (id: string) => Note | undefined,
): unknown {
  if (!fates.size || data == null) return data;
  if (!Array.isArray(data)) {
    const note = data as Note;
    const fate = typeof note.id === "string" ? fates.get(note.id) : undefined;
    return fate && !sameFate(note, fate) ? withFate(note, fate) : data;
  }
  const belongs = listRule(key);
  let changed = false;
  const listed = new Set<string>();
  const kept: Note[] = [];
  for (const note of data as Note[]) {
    listed.add(note.id);
    const fate = fates.get(note.id);
    if (!fate) {
      kept.push(note);
      continue;
    }
    const next = sameFate(note, fate) ? note : withFate(note, fate);
    if (!belongs(next)) {
      changed = true;
      continue;
    }
    if (next !== note) changed = true;
    kept.push(next);
  }
  const joining: Note[] = [];
  for (const [id, fate] of fates) {
    if (listed.has(id)) continue;
    const base = known(id);
    if (!base) continue;
    const next = withFate(base, fate);
    if (belongs(next)) joining.push(next);
  }
  if (!joining.length && !changed) return data;
  return [...joining, ...kept];
}

/** The tags list with the tags made offline that the server lacks still in it. */
export function overlayTags(
  data: unknown,
  actions: readonly NoteAction[],
): unknown {
  if (!Array.isArray(data)) return data;
  const tags = data as Tag[];
  const missing = actions.flatMap((action) =>
    action.kind === "createTag" && !tags.some((t) => t.id === action.tag.id)
      ? [{ ...action.tag, version: 0, position: null } satisfies Tag]
      : [],
  );
  return missing.length ? [...tags, ...missing] : data;
}
