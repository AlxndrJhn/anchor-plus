// @vitest-environment jsdom
import { expect, it } from "vitest";
import { QUILL_FORMATS, QUILL_MODULES } from "./quill";
import { registerNoteFormats } from "./quill-formats";

it("keeps the browser from translating the text of the note editor", async () => {
  const { Quill } = await import("react-quill-new");
  registerNoteFormats(
    Quill as unknown as Parameters<typeof registerNoteFormats>[0],
  );
  const host = document.createElement("div");
  document.body.append(host);

  const quill = new Quill(host, {
    formats: [...QUILL_FORMATS],
    modules: QUILL_MODULES,
  });

  expect(quill.root.getAttribute("translate")).toBe("no");
});
