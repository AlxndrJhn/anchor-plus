// @vitest-environment jsdom
import { describe, expect, it } from "vitest";
import { QUILL_FORMATS, QUILL_MODULES, type QuillInstance } from "./quill";
import { registerNoteFormats } from "./quill-formats";

// jsdom lays nothing out; Quill measures the selection when it focuses.
Range.prototype.getBoundingClientRect = () => new DOMRect();
Range.prototype.getClientRects = () =>
  [] as unknown as ReturnType<Range["getClientRects"]>;

async function makeQuill(): Promise<QuillInstance> {
  const { Quill } = await import("react-quill-new");
  registerNoteFormats(
    Quill as unknown as Parameters<typeof registerNoteFormats>[0],
  );
  const host = document.createElement("div");
  document.body.append(host);
  const quill = new Quill(host, {
    formats: [...QUILL_FORMATS],
    modules: QUILL_MODULES,
  }) as unknown as QuillInstance;
  quill.setContents({
    ops: [
      { insert: "run " },
      { insert: "pnpm", attributes: { code: true } },
      { insert: "\n" },
    ],
  });
  return quill;
}

const caretFormat = (quill: QuillInstance) => {
  const at = quill.getSelection()?.index ?? 0;
  return { at, isCode: !!quill.getFormat().code };
};

/** Types `text` at `index` as one step of its own. */
function type(quill: QuillInstance, index: number, op: object) {
  quill.history.cutoff();
  quill.setSelection(index, 0, "silent");
  quill.updateContents({ ops: [{ retain: index }, op] }, "user");
  quill.history.cutoff();
}

describe("Undo and Redo next to inline code", () => {
  it("types plain text once Undo takes back the words after the code", async () => {
    const quill = await makeQuill();
    type(quill, 8, { insert: " now" });

    quill.history.undo();

    expect(quill.getText()).toBe("run pnpm\n");
    expect(caretFormat(quill)).toEqual({ at: 8, isCode: false });
  });

  it("types plain text once Redo deletes up to the code again", async () => {
    const quill = await makeQuill();
    type(quill, 8, { insert: " now" });
    type(quill, 8, { delete: 4 });

    quill.history.undo();
    quill.history.redo();

    expect(quill.getText()).toBe("run pnpm\n");
    expect(caretFormat(quill)).toEqual({ at: 8, isCode: false });
  });

  it("keeps typing code when the step was typing code", async () => {
    const quill = await makeQuill();
    type(quill, 8, { insert: " dev", attributes: { code: true } });

    quill.history.undo();
    expect(caretFormat(quill)).toEqual({ at: 8, isCode: true });

    quill.history.redo();
    expect(caretFormat(quill)).toEqual({ at: 12, isCode: true });
  });

  it("does nothing with no step to take back", async () => {
    const quill = await makeQuill();
    quill.setSelection(8, 0, "silent");
    quill.history.undo();
    quill.history.redo();
    expect(caretFormat(quill)).toEqual({ at: 8, isCode: true });
  });
});
