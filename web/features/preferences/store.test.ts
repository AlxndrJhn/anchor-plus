import { describe, expect, it } from "vitest";
import { migratePreferences, usePreferencesStore } from "./store";

describe("migratePreferences", () => {
  it("keeps every list folded in a note folded as a whole", () => {
    const { editor } = migratePreferences(
      { editor: { burnDeleted: true, foldedChecklistNoteIds: ["n1"] } },
      1,
    );
    expect(editor).toEqual({
      burnDeleted: true,
      foldedChecklists: [{ noteId: "n1", lists: "all" }],
    });
  });

  it("still turns burning off in the oldest saves", () => {
    const { editor } = migratePreferences({ editor: { burnDeleted: true } }, 0);
    expect(editor).toEqual({ foldedChecklists: [] });
  });
});

describe("setFoldedChecklists", () => {
  it("replaces a note's lists and forgets it when all are open", () => {
    const { setFoldedChecklists } = usePreferencesStore.getState();
    const saved = () => usePreferencesStore.getState().editor.foldedChecklists;
    setFoldedChecklists("n1", [0]);
    setFoldedChecklists("n2", [1]);
    setFoldedChecklists("n1", [0, 2]);
    expect(saved()).toEqual([
      { noteId: "n2", lists: [1] },
      { noteId: "n1", lists: [0, 2] },
    ]);
    setFoldedChecklists("n1", []);
    expect(saved()).toEqual([{ noteId: "n2", lists: [1] }]);
  });
});
