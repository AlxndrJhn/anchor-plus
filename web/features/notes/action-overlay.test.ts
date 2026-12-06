import { describe, expect, it } from "vitest";
import { fatesOf, overlayNotes, overlayTags } from "./action-overlay";
import type { Note } from "./types";

const note = (id: string, extra: Partial<Note> = {}): Note => ({
  id,
  title: id,
  content: "",
  isPinned: false,
  isArchived: false,
  background: null,
  tagIds: [],
  state: "active",
  version: 1,
  createdAt: "2026-12-01T00:00:00Z",
  updatedAt: "2026-12-01T00:00:00Z",
  userId: "u",
  permission: "owner",
  ...extra,
});

const nothingKnown = () => undefined;

describe("overlayNotes", () => {
  it("leaves data alone when nothing waits", () => {
    const list = [note("a")];
    expect(overlayNotes(["notes", null], list, new Map(), nothingKnown)).toBe(
      list,
    );
  });

  it("takes a trashed note out of the lists and marks its own query", () => {
    const fates = fatesOf([{ kind: "trash", noteIds: ["a"] }]);
    const list = [note("a"), note("b")];
    expect(
      (overlayNotes(["notes", null], list, fates, nothingKnown) as Note[]).map(
        (n) => n.id,
      ),
    ).toEqual(["b"]);
    expect(
      (overlayNotes(["notes", "a"], note("a"), fates, nothingKnown) as Note)
        .state,
    ).toBe("trashed");
  });

  it("puts a note trashed then restored back from what is known of it", () => {
    const a = note("a");
    const fates = fatesOf([
      { kind: "trash", noteIds: ["a"] },
      { kind: "restore", noteIds: ["a"] },
    ]);
    const shown = overlayNotes(["notes", null], [note("b")], fates, (id) =>
      id === "a" ? { ...a, state: "trashed" } : undefined,
    ) as Note[];
    expect(shown.map((n) => [n.id, n.state])).toEqual([
      ["a", "active"],
      ["b", "active"],
    ]);
  });

  it("pins in place and keeps the same array when already pinned", () => {
    const fates = fatesOf([{ kind: "pin", noteIds: ["a"], isPinned: true }]);
    const shown = overlayNotes(
      ["notes", null],
      [note("a")],
      fates,
      nothingKnown,
    ) as Note[];
    expect(shown[0].isPinned).toBe(true);
    expect(overlayNotes(["notes", null], shown, fates, nothingKnown)).toBe(
      shown,
    );
  });

  it("moves an archived note from the notes to the archive", () => {
    const a = note("a", { tagIds: ["t"] });
    const fates = fatesOf([
      { kind: "archive", noteIds: ["a"], isArchived: true },
    ]);
    const known = (id: string) => (id === "a" ? a : undefined);
    expect(overlayNotes(["notes", "t"], [a], fates, known)).toEqual([]);
    expect(
      (overlayNotes(["notes", "archived"], [], fates, known) as Note[]).map(
        (n) => [n.id, n.isArchived],
      ),
    ).toEqual([["a", true]]);
  });

  it("keeps a tag's list to the notes with that tag", () => {
    const a = note("a", { isArchived: true });
    const fates = fatesOf([
      { kind: "archive", noteIds: ["a"], isArchived: false },
    ]);
    expect(overlayNotes(["notes", "t"], [], fates, () => a)).toEqual([]);
  });
});

describe("overlayTags", () => {
  it("adds tags made offline that the list lacks, once", () => {
    const actions = [
      { kind: "createTag", tag: { id: "t2", name: "New" } } as const,
    ];
    const listed = [{ id: "t1", name: "Old", version: 1 }];
    const shown = overlayTags(listed, actions) as { id: string }[];
    expect(shown.map((t) => t.id)).toEqual(["t1", "t2"]);
    expect(overlayTags(shown, actions)).toBe(shown);
  });
});
