import { describe, expect, it } from "vitest";
import { holdsNothingToCopy, noteToPlainText } from "./note-text";

const content = (ops: object[]) => JSON.stringify({ ops });

describe("noteToPlainText", () => {
  it("writes checklists, bullets and numbers as text", () => {
    expect(
      noteToPlainText(
        "Trip",
        content([
          { insert: "Pack" },
          { insert: "\n" },
          { insert: "Socks" },
          { insert: "\n", attributes: { list: "checked" } },
          { insert: "Hat" },
          { insert: "\n", attributes: { list: "unchecked", indent: 1 } },
          { insert: "One" },
          { insert: "\n", attributes: { list: "ordered" } },
          { insert: "Two" },
          { insert: "\n", attributes: { list: "ordered" } },
          { insert: "Dot" },
          { insert: "\n", attributes: { list: "bullet" } },
        ]),
      ),
    ).toBe("Trip\n\nPack\n☑ Socks\n  ☐ Hat\n1. One\n2. Two\n• Dot");
  });

  it("leaves out an empty title or body", () => {
    expect(noteToPlainText("", content([{ insert: "Hi\n" }]))).toBe("Hi");
    expect(noteToPlainText("Only", null)).toBe("Only");
  });
});

describe("holdsNothingToCopy", () => {
  it("sees a note with no title, text or file as empty", () => {
    expect(holdsNothingToCopy("", content([{ insert: "\n" }]), 0)).toBe(true);
    expect(holdsNothingToCopy("  ", null, 0)).toBe(true);
  });

  it("counts a title, text or file as something to copy", () => {
    expect(holdsNothingToCopy("Trip", null, 0)).toBe(false);
    expect(holdsNothingToCopy("", content([{ insert: "Socks\n" }]), 0)).toBe(
      false,
    );
    expect(holdsNothingToCopy("", null, 1)).toBe(false);
  });

  it("counts an empty checklist item as something to copy", () => {
    expect(
      holdsNothingToCopy(
        "",
        content([{ insert: "\n", attributes: { list: "unchecked" } }]),
        0,
      ),
    ).toBe(false);
  });
});
