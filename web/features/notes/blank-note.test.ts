import { describe, expect, it, vi } from "vitest";
import { discardBlankNote, holdsNothingElse, isDraftBlank } from "./blank-note";
import type { NoteDraft } from "./save-queue";
import type { Note } from "./types";

const blankDraft: NoteDraft = {
  title: "",
  content: "",
  isPinned: false,
  background: null,
  tagIds: [],
  reminder: null,
};

function makeNote(overrides: Partial<Note> = {}): Note {
  return {
    id: "n1",
    title: "",
    content: "",
    isPinned: false,
    isArchived: false,
    background: null,
    state: "active",
    version: 3,
    createdAt: "2026-01-01T00:00:00.000Z",
    updatedAt: "2026-01-01T00:00:00.000Z",
    userId: "u1",
    tagIds: [],
    permission: "owner",
    ...overrides,
  };
}

const text = (value: string) => JSON.stringify({ ops: [{ insert: value }] });

describe("a blank draft", () => {
  it("holds no title, text, pin, background or reminder", () => {
    expect(isDraftBlank(blankDraft, [])).toBe(true);
    expect(isDraftBlank({ ...blankDraft, title: "   " }, [])).toBe(true);
    expect(isDraftBlank({ ...blankDraft, content: text("\n") }, [])).toBe(true);
    expect(isDraftBlank({ ...blankDraft, title: "Milk" }, [])).toBe(false);
    expect(isDraftBlank({ ...blankDraft, content: text("hi\n") }, [])).toBe(
      false,
    );
    expect(isDraftBlank({ ...blankDraft, isPinned: true }, [])).toBe(false);
    expect(isDraftBlank({ ...blankDraft, background: "sea" }, [])).toBe(false);
    expect(
      isDraftBlank(
        {
          ...blankDraft,
          reminder: {
            remindAt: "2026-02-01T00:00:00.000Z",
            recurrence: "none",
            version: 0,
          },
        },
        [],
      ),
    ).toBe(false);
  });

  it("counts an empty checklist or heading as something", () => {
    const checklist = JSON.stringify({
      ops: [{ insert: "\n", attributes: { list: "unchecked" } }],
    });
    expect(isDraftBlank({ ...blankDraft, content: checklist }, [])).toBe(false);
  });

  it("keeps only the tags it started with out of the way", () => {
    expect(isDraftBlank({ ...blankDraft, tagIds: ["t1"] }, ["t1"])).toBe(true);
    expect(isDraftBlank({ ...blankDraft, tagIds: ["t2"] }, ["t1"])).toBe(false);
  });
});

describe("a note that holds nothing else", () => {
  it("is in the notes list, the person's own, with nothing on it", () => {
    expect(holdsNothingElse(makeNote(), [])).toBe(true);
  });

  it.each<[string, Partial<Note>]>([
    ["archived", { isArchived: true }],
    ["trashed", { state: "trashed" }],
    ["pinned", { isPinned: true }],
    ["shared", { shareIds: ["s1"] }],
    ["linked", { publicLink: "viewer" }],
    ["holding a file", { attachmentCount: 1 }],
    ["locked", { lock: "pin" }],
    ["frozen", { isFrozen: true }],
    ["someone else's", { permission: "editor" }],
    ["tagged", { tagIds: ["t1"] }],
  ])("is kept when %s", (_, overrides) => {
    expect(holdsNothingElse(makeNote(overrides), [])).toBe(false);
  });
});

describe("discarding a blank note", () => {
  const run = (
    overrides: Partial<Parameters<typeof discardBlankNote>[0]> = {},
  ) => {
    const deleteNote = vi.fn(async () => {});
    const done = discardBlankNote({
      id: "n1",
      startTagIds: [],
      settled: async () => {},
      hasUnsent: () => false,
      knownVersion: () => 3,
      getNote: async () => makeNote({ title: "Old", content: text("old\n") }),
      deleteNote,
      ...overrides,
    });
    return { done, deleteNote };
  };

  it("deletes the note once its saves have landed", async () => {
    const order: string[] = [];
    const { done, deleteNote } = run({
      settled: async () => {
        order.push("settled");
      },
      getNote: async () => {
        order.push("fetched");
        return makeNote({ title: "Old", content: text("old\n") });
      },
    });
    expect(await done).toBe(true);
    expect(order).toEqual(["settled", "fetched"]);
    expect(deleteNote).toHaveBeenCalledWith("n1");
  });

  it("keeps a note with an edit still waiting to go up", async () => {
    const { done, deleteNote } = run({ hasUnsent: () => true });
    expect(await done).toBe(false);
    expect(deleteNote).not.toHaveBeenCalled();
  });

  it("keeps a note whose text was changed elsewhere", async () => {
    const { done, deleteNote } = run({
      getNote: async () =>
        makeNote({ version: 4, content: text("from elsewhere\n") }),
    });
    expect(await done).toBe(false);
    expect(deleteNote).not.toHaveBeenCalled();
  });

  it("deletes a newer copy that is blank as well", async () => {
    const { done } = run({ getNote: async () => makeNote({ version: 5 }) });
    expect(await done).toBe(true);
  });

  it("keeps a note the server has a file or share on", async () => {
    for (const note of [
      makeNote({ attachmentCount: 1 }),
      makeNote({ shareIds: ["s1"] }),
    ]) {
      const { done, deleteNote } = run({ getNote: async () => note });
      expect(await done).toBe(false);
      expect(deleteNote).not.toHaveBeenCalled();
    }
  });

  it("keeps the note when the server can't be reached", async () => {
    const { done, deleteNote } = run({
      getNote: () => Promise.reject(new Error("offline")),
    });
    expect(await done).toBe(false);
    expect(deleteNote).not.toHaveBeenCalled();
  });
});
