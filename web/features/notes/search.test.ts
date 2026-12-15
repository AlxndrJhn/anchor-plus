import { describe, expect, it } from "vitest";
import { matchesSearch } from "./search";
import type { Note } from "./types";

const note = (fields: Partial<Note>) =>
  ({
    title: "Groceries",
    content: JSON.stringify({ ops: [{ insert: "Milk and bread\n" }] }),
    ...fields,
  }) as Note;

describe("matchesSearch", () => {
  it("finds the term in the title or the text", () => {
    expect(matchesSearch(note({}), "groceries")).toBe(true);
    expect(matchesSearch(note({}), "bread")).toBe(true);
    expect(matchesSearch(note({}), "dentist")).toBe(false);
  });

  it("finds the term in the text read from the note's pictures", () => {
    const withPicture = note({ pictureText: "Call the Dentist on Monday" });
    expect(matchesSearch(withPicture, "dentist")).toBe(true);
    expect(matchesSearch(note({}), "dentist")).toBe(false);
  });

  it("ignores accents, typed or not", () => {
    const apples = note({ title: "Äpfel", content: null });
    expect(matchesSearch(apples, "apfel")).toBe(true);
    expect(matchesSearch(note({ title: "Apfelkuchen" }), "äpfel")).toBe(true);
    expect(matchesSearch(note({ title: "Café" }), "cafe")).toBe(true);
    expect(matchesSearch(note({ title: "Hauptstraße" }), "strasse")).toBe(true);
    expect(matchesSearch(note({ title: "STRASSE" }), "straße")).toBe(true);
    expect(matchesSearch(apples, "birne")).toBe(false);
  });

  it("treats regex characters as text", () => {
    expect(matchesSearch(note({ title: "a+b (c)" }), "+b (c")).toBe(true);
    expect(matchesSearch(note({ title: "ab" }), "a.")).toBe(false);
  });

  it("matches everything without a term", () => {
    expect(matchesSearch(note({}), "")).toBe(true);
  });

  it("finds a locked note by its text and pictures too", () => {
    const locked = note({ id: "n1", lock: "pin", pictureText: "Dentist" });
    expect(matchesSearch(locked, "groceries")).toBe(true);
    expect(matchesSearch(locked, "bread")).toBe(true);
    expect(matchesSearch(locked, "dentist")).toBe(true);
    expect(matchesSearch(locked, "birne")).toBe(false);
  });

  describe("tag names", () => {
    const names = new Map([
      ["t-work", "Work"],
      ["t-trip", "Lisbon trip"],
      ["t-cafe", "Café"],
    ]);
    const tagNameOf = (id: string) => names.get(id);

    it("finds a note by one of its tag names, with or without #", () => {
      const plan = note({ tagIds: ["t-trip", "t-work"] });
      expect(matchesSearch(plan, "work", tagNameOf)).toBe(true);
      expect(matchesSearch(plan, "#wo", tagNameOf)).toBe(true);
      expect(matchesSearch(plan, "#lisbon trip", tagNameOf)).toBe(true);
      expect(matchesSearch(plan, "on tr", tagNameOf)).toBe(true);
      expect(matchesSearch(plan, "#garden", tagNameOf)).toBe(false);
    });

    it("ignores case and accents in tag names", () => {
      const tagged = note({ tagIds: ["t-cafe"] });
      expect(matchesSearch(tagged, "#cafe", tagNameOf)).toBe(true);
      expect(matchesSearch(tagged, "CAFÉ", tagNameOf)).toBe(true);
    });

    it("still finds # typed in the text", () => {
      const hashInText = note({
        content: JSON.stringify({ ops: [{ insert: "Ask about #work\n" }] }),
      });
      expect(matchesSearch(hashInText, "#work", tagNameOf)).toBe(true);
      expect(matchesSearch(hashInText, "#trip", tagNameOf)).toBe(false);
    });

    it("skips tags that are gone and notes without tags", () => {
      expect(
        matchesSearch(note({ tagIds: ["t-gone"] }), "gone", tagNameOf),
      ).toBe(false);
      expect(matchesSearch(note({}), "work", tagNameOf)).toBe(false);
      expect(matchesSearch(note({ tagIds: ["t-work"] }), "work")).toBe(false);
    });

    it("finds a renamed tag by its new name only", () => {
      const tagged = note({ tagIds: ["t-work"] });
      expect(matchesSearch(tagged, "work", tagNameOf)).toBe(true);
      const renamed = (id: string) => (id === "t-work" ? "Office" : undefined);
      expect(matchesSearch(tagged, "office", renamed)).toBe(true);
      expect(matchesSearch(tagged, "work", renamed)).toBe(false);
    });
  });
});
