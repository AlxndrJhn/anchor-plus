import { HIGHLIGHTS } from "@/lib/design/tokens";
import { translate } from "@/lib/i18n";
import {
  FLOWCHART_EMBED,
  flowchartLabel,
  flowchartSvg,
  parseFlowchart,
} from "./flowcharts";
import { COPY_MARK, htmlToNoteText, isAnchorCopy } from "./html-to-note-text";
import { INLINE_IMAGE_EMBED, parseInlineImage } from "./inline-images";
import { LINK_PROTOCOLS } from "./link-utils";
import { LIVE_IMAGE_EMBED, parseLiveImage } from "./live-images";
import {
  deleteWholeLines,
  isWholeLines,
  keepTextStyles,
  keepTextStylesOnEmptyLine,
  type QuillInstance,
} from "./quill";
import { LINE_FORMATS } from "./quill-lines";
import { pagesLabel, parseScan, SCAN_EMBED, scanTitle } from "./scans";
import { FONTS, inkFor, isHexColor } from "./text-style";

type QuillStatic = {
  import: (path: string) => unknown;
  register: (
    target: unknown,
    moduleOrOverwrite?: unknown,
    overwrite?: boolean,
  ) => void;
};

type Range = { index: number; length: number };
type Formats = Record<string, unknown>;

let registered = false;

const isHighlight = (value: unknown): value is (typeof HIGHLIGHTS)[number] =>
  (HIGHLIGHTS as readonly unknown[]).includes(value);

/** Highlights are <mark class="hl" data-hl="<name>">, read by lib/highlight-paint.ts. */
export function registerNoteFormats(Quill: QuillStatic) {
  if (registered) return;
  registered = true;
  const Inline = Quill.import("blots/inline") as {
    new (...args: never[]): object;
    create(value: unknown): HTMLElement;
  };
  class Highlight extends Inline {
    static blotName = "highlight";
    static tagName = "MARK";
    static className = "hl";
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      if (isHexColor(value)) {
        // A picked colour, rather than one of the named ones.
        node.setAttribute("data-hl", "custom");
        node.style.setProperty("--hl-custom", value);
        node.style.setProperty("--hl-custom-ink", inkFor(value));
      } else
        node.setAttribute("data-hl", isHighlight(value) ? value : "yellow");
      return node;
    }
    static formats(node: HTMLElement) {
      const name = node.getAttribute("data-hl");
      if (name === "custom") {
        const color = node.style.getPropertyValue("--hl-custom").trim();
        return isHexColor(color) ? color : undefined;
      }
      return isHighlight(name) ? name : undefined;
    }
  }
  Quill.register(Highlight, true);

  const Code = Quill.import("formats/code") as typeof Inline;
  /** Spell check stays out of inline code, as in code blocks. */
  class InlineCode extends Code {
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      node.setAttribute("spellcheck", "false");
      return node;
    }
  }
  Quill.register(InlineCode, true);

  // A picture placed in the text on Android. Kept as it came, so editing the
  // note here never drops it; the picture loads in showInlineImages.
  const Embed = Quill.import("blots/embed") as {
    new (...args: never[]): object;
    create(value: unknown): HTMLElement;
  };
  class NoteImage extends Embed {
    static blotName = INLINE_IMAGE_EMBED;
    static tagName = "SPAN";
    static className = "note-image";
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      node.setAttribute("data-value", typeof value === "string" ? value : "");
      const image = parseInlineImage(value);
      if (!image) return node;
      node.dataset.id = image.id;
      if (image.width)
        node.style.setProperty("--note-image-width", `${image.width * 100}%`);
      const img = document.createElement("img");
      // Never empty: the picture is part of the note, not decoration.
      img.alt =
        image.caption?.trim() || translate("noteHooks.quillFormats")("picture");
      img.draggable = false;
      node.appendChild(img);
      if (image.caption) {
        const caption = document.createElement("span");
        caption.className = "note-image-caption";
        caption.textContent = image.caption;
        node.appendChild(caption);
      }
      return node;
    }
    static value(node: HTMLElement) {
      return node.getAttribute("data-value") ?? "";
    }
  }
  Quill.register(NoteImage, true);

  // A camera or screen shown live (see live-hub.ts); its video is attached
  // in useLiveImages, the stored value kept as it came.
  class LiveImageEmbed extends Embed {
    static blotName = LIVE_IMAGE_EMBED;
    static tagName = "SPAN";
    static className = "live-image";
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      node.setAttribute("data-value", typeof value === "string" ? value : "");
      const image = parseLiveImage(value);
      if (!image) return node;
      node.dataset.id = image.id;
      node.dataset.source = image.source;
      if (image.width)
        node.style.setProperty("--note-image-width", `${image.width * 100}%`);
      const frame = document.createElement("span");
      frame.className = "live-frame";
      const video = document.createElement("video");
      video.muted = true;
      video.autoplay = true;
      video.playsInline = true;
      video.setAttribute(
        "aria-label",
        translate("noteHooks.quillFormats")(
          image.source === "screen" ? "liveScreen" : "liveCamera",
        ),
      );
      frame.appendChild(video);
      const status = document.createElement("span");
      status.className = "live-status";
      frame.appendChild(status);
      // The red dot, which a tap turns into an anchor and back; then how
      // many watch (use-live-images.ts fills it in).
      const badge = document.createElement("span");
      badge.className = "live-badge";
      badge.innerHTML =
        '<span class="live-mark" aria-hidden="true"><span class="live-dot"></span>' +
        '<svg class="live-anchor" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">' +
        '<path d="M12 22V8"/><path d="M5 12H2a10 10 0 0 0 20 0h-3"/><circle cx="12" cy="5" r="3"/></svg></span>' +
        `<span class="live-word">${translate("noteHooks.quillFormats")("live")}</span><span class="live-viewers" hidden></span>`;
      frame.appendChild(badge);
      node.appendChild(frame);
      return node;
    }
    static value(node: HTMLElement) {
      return node.getAttribute("data-value") ?? "";
    }
  }
  Quill.register(LiveImageEmbed, true);

  // A flowchart, drawn from its stored value; flowchart-tools.tsx opens it
  // to edit. Kept as it came, so the value survives a round trip.
  class FlowchartEmbed extends Embed {
    static blotName = FLOWCHART_EMBED;
    static tagName = "SPAN";
    static className = "flowchart";
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      node.setAttribute("data-value", typeof value === "string" ? value : "");
      const chart = parseFlowchart(value);
      if (!chart) return node;
      const frame = document.createElement("span");
      frame.className = "flowchart-frame";
      frame.innerHTML = flowchartSvg(chart, flowchartLabel(chart));
      node.appendChild(frame);
      return node;
    }
    static value(node: HTMLElement) {
      return node.getAttribute("data-value") ?? "";
    }
  }
  Quill.register(FlowchartEmbed, true);

  // A scanned document: its title, page count and pages drawn small
  // (scan-render.ts showScans fills them in); scan-tools.tsx opens it.
  class ScanEmbed extends Embed {
    static blotName = SCAN_EMBED;
    static tagName = "SPAN";
    static className = "scan";
    static create(value: unknown) {
      // biome-ignore lint/complexity/noThisInStatic: Parchment's create reads this.tagName
      const node = super.create(value);
      node.setAttribute("data-value", typeof value === "string" ? value : "");
      const scan = parseScan(value);
      if (!scan) return node;
      const card = document.createElement("span");
      card.className = "scan-card";
      const head = document.createElement("span");
      head.className = "scan-head";
      const title = document.createElement("span");
      title.className = "scan-title";
      title.textContent = scanTitle(scan);
      const count = document.createElement("span");
      count.className = "scan-count";
      count.textContent = pagesLabel(scan.pages.length);
      const pdf = document.createElement("button");
      pdf.type = "button";
      pdf.className = "scan-pdf";
      pdf.textContent = "PDF";
      pdf.title = translate("noteHooks.quillFormats")("downloadPdf");
      pdf.setAttribute(
        "aria-label",
        translate("noteHooks.quillFormats")("downloadPdf"),
      );
      pdf.contentEditable = "false";
      head.append(title, count, pdf);
      const pages = document.createElement("span");
      pages.className = "scan-pages";
      for (const _ of scan.pages.slice(0, 6)) {
        const img = document.createElement("img");
        img.alt = "";
        img.draggable = false;
        pages.appendChild(img);
      }
      if (scan.pages.length > 6) {
        const more = document.createElement("span");
        more.className = "scan-more";
        more.textContent = `+${scan.pages.length - 6}`;
        pages.appendChild(more);
      }
      card.append(head, pages);
      node.appendChild(card);
      return node;
    }
    static value(node: HTMLElement) {
      return node.getAttribute("data-value") ?? "";
    }
  }
  Quill.register(ScanEmbed, true);

  // A line's alignment, written as its text-align (Quill's default is a
  // class), so a copy keeps it in other apps and a paste brings it in.
  const AlignStyle = Quill.import("attributors/style/align");
  Quill.register(AlignStyle, true);

  // A font for the selected text, written as its font-family.
  const FontStyle = Quill.import("attributors/style/font") as {
    whitelist: string[] | null;
  };
  FontStyle.whitelist = FONTS.map((font) => font.value);
  Quill.register(FontStyle, true);
  const List = Quill.import("formats/list") as {
    new (...args: never[]): { length(): number };
  };
  /** The line a copy starts at the end of. */
  let copiedFromEnd: unknown = null;
  class ListItem extends List {
    /** Tells an empty item from the ones Quill puts around a deeper copy. */
    get html() {
      const hasText = this.length() > 1 && this !== copiedFromEnd;
      return hasText ? undefined : () => "<br>";
    }
  }
  Quill.register(ListItem, true);

  const Delta = Quill.import("delta") as DeltaStatic;
  const Clipboard = Quill.import("modules/clipboard") as {
    new (
      ...args: never[]
    ): {
      quill: ClipboardQuill;
      onCaptureCopy(e: ClipboardEvent, isCut?: boolean): void;
      onCopy(range: Range, isCut?: boolean): { html: string; text: string };
    };
  };
  class NoteClipboard extends Clipboard {
    onCaptureCopy(e: ClipboardEvent, isCut = false) {
      const quill = this.quill as unknown as QuillInstance;
      const range = quill.getSelection();
      if (range && !range.length) return;
      if (
        !isCut ||
        e.defaultPrevented ||
        !range ||
        !isWholeLines(quill, range)
      ) {
        const format = isCut ? quill.getFormat() : {};
        super.onCaptureCopy(e, isCut);
        if (isCut) keepTextStylesOnEmptyLine(quill, format);
        return;
      }
      e.preventDefault();
      const { html, text } = this.onCopy(range, true);
      e.clipboardData?.setData("text/plain", text);
      e.clipboardData?.setData("text/html", html);
      deleteWholeLines(quill, range);
    }

    onCopy(range: Range, isCut = false) {
      const [firstLine, offset] = this.quill.getLine(range.index);
      copiedFromEnd = firstLine?.length() === offset + 1 ? firstLine : null;
      const { html, text } = super.onCopy(range, isCut);
      copiedFromEnd = null;
      // Quill writes every space as &nbsp;, which other apps won't wrap at.
      const spaced = html.replace(/(?<=[^\s>;])&nbsp;(?=[^\s<&])/g, " ");
      // Whole code lines with more code after them get a line break too many.
      const after = this.quill.getFormat(range.index + range.length);
      const isInCode = text.endsWith("\n") && after["code-block"];
      const trimmed = isInCode
        ? spaced.replace(/\n(?=\n<\/pre>$)/, "")
        : spaced;
      return { html: `${COPY_MARK}${trimmed}`, text };
    }

    onPaste(range: Range, data: { text?: string; html?: string }) {
      const quill = this.quill;
      const text = data.text?.replace(/\r\n?/g, "\n");
      const formats = quill.getFormat(range.index, range.length ? 1 : 0);
      const rich = htmlToNoteText(data.html ?? "");
      const isRich =
        rich.ops.some((op) => typeof op.insert !== "string") ||
        !/^\n?$/.test(plainText(rich));
      if (!text && !isRich) return;
      const line = lineFormatsOf(formats);
      const [caretLine, offset] = quill.getLine(range.index);
      const hasTextBefore = offset > 0;
      const isLineEmpty = (caretLine?.length() ?? 1) <= 1;
      const before = formats.link;
      const after = quill.getFormat(range.index + range.length, 1).link;
      // Quill gives pasted text the link at the caret; keep it only inside a link.
      const keepsLink = !!before && before === after;
      const inline = pick(
        formats,
        (key) => !LINE_FORMATS.includes(key) && (keepsLink || key !== "link"),
      );

      const [endLine, endOffset] = quill.getLine(range.index + range.length);
      const rest = (endLine?.length() ?? 1) - 1 - endOffset;
      const isBeforeText = offset === 0 && rest > 0;
      let pasted: DeltaInstance;
      let lastLine: Formats | null = null;
      if (formats["code-block"]) {
        pasted = new Delta().insert(
          text || plainText(rich).replace(/\n$/, ""),
          {
            "code-block": formats["code-block"],
          },
        );
      } else if (isRich) {
        pasted = rich;
        const last = pasted.ops[pasted.ops.length - 1];
        const lastFormats = lineFormatsOf(last?.attributes ?? {});
        // Only Anchor's own copies say whether their last line was whole.
        const isOwnCopy = isAnchorCopy(data.html ?? "");
        const isPartial = isOwnCopy && !!text && !text.endsWith("\n");
        const keepsKinds = isOwnCopy && hasLineKind(rich);
        const dropsBreak = isOwnCopy
          ? isPartial || rest === 0
          : rest === 0 || !Object.keys(lastFormats).length;
        if (
          typeof last?.insert === "string" &&
          last.insert.endsWith("\n") &&
          dropsBreak
        ) {
          pasted = pasted.compose(
            new Delta().retain(pasted.length() - 1).delete(1),
          );
          if (
            (isPartial || rest === 0) &&
            (keepsKinds || Object.keys(lastFormats).length)
          )
            lastLine = lastFormats;
        }
        const isAbove = isOwnCopy && !isPartial && isBeforeText;
        pasted = formatLines(pasted, {
          line: isAbove ? {} : line,
          next: isAbove || keepsKinds ? {} : nextLineOf(line),
          hasTextBefore,
          inline: {},
        });
      } else {
        pasted = formatLines(new Delta().insert(text ?? ""), {
          line,
          next: nextLineOf(line),
          hasTextBefore,
          inline,
        });
      }

      const hasBreak = pasted.ops.some(
        (op) => typeof op.insert === "string" && op.insert.includes("\n"),
      );
      let tail: Formats =
        endLine && endLine !== caretLine && endOffset > 0
          ? { ...clearing(endLine.formats()), ...line }
          : {};
      if (lastLine && (hasBreak || isLineEmpty)) {
        tail = {
          ...clearing(endLine?.formats() ?? {}),
          ...clearing(line),
          ...lastLine,
        };
      } else if (hasBreak && !isBeforeText) {
        tail = { ...tail, ...nextLineChange(line) };
      }
      const change = new Delta()
        .retain(range.index)
        .delete(range.length)
        .concat(pasted);
      if (Object.keys(tail).length) change.retain(rest).retain(1, tail);
      const end = range.index + pasted.length();
      quill.history.cutoff();
      quill.updateContents(change, "user");
      quill.history.cutoff();
      quill.setSelection(end, 0, "silent");
      quill.scrollSelectionIntoView();
    }
  }

  function formatLines(
    pasted: DeltaInstance,
    options: {
      line: Formats;
      next: Formats;
      hasTextBefore: boolean;
      inline: Formats;
    },
  ): DeltaInstance {
    const { line, next, hasTextBefore, inline } = options;
    const out = new Delta();
    let isFirst = true;
    for (const op of pasted.ops) {
      if (typeof op.insert !== "string") {
        out.insert(op.insert, op.attributes);
        continue;
      }
      const own = op.attributes ?? {};
      const ownLine = lineFormatsOf(own);
      const hasOwnLine = Object.keys(ownLine).length > 0;
      const textFormats = {
        ...inline,
        ...pick(own, (key) => !LINE_FORMATS.includes(key)),
      };
      op.insert.split("\n").forEach((part, i) => {
        if (i > 0) {
          const lineFormats = isFirst
            ? hasOwnLine && !(hasTextBefore && Object.keys(line).length)
              ? ownLine
              : line
            : hasOwnLine
              ? ownLine
              : next;
          out.insert("\n", lineFormats);
          isFirst = false;
        }
        if (part) out.insert(part, textFormats);
      });
    }
    return out;
  }

  Quill.register("modules/clipboard", NoteClipboard, true);

  const Input = Quill.import("modules/input") as {
    new (
      ...args: never[]
    ): {
      quill: QuillInstance;
      deleteRange(range: Range): void;
    };
  };
  class NoteInput extends Input {
    replaceText(range: Range, text = "") {
      if (!range.length) return false;
      const quill = this.quill;
      const formats = text ? typedFormats(quill, range) : {};
      this.deleteRange(range);
      if (text)
        quill.updateContents(
          new Delta().retain(range.index).insert(text, formats),
          "user",
        );
      quill.setSelection(range.index + text.length, 0, "silent");
      return true;
    }

    handleCompositionStart() {
      const quill = this.quill;
      const range = quill.getSelection();
      if (!range?.length) return;
      const formats = pick(
        typedFormats(quill, range),
        (key) => !LINE_FORMATS.includes(key),
      );
      this.replaceText(range);
      for (const [name, value] of Object.entries(formats))
        quill.format(name, value, "silent");
    }
  }
  Quill.register("modules/input", NoteInput, true);

  const Keyboard = Quill.import("modules/keyboard") as {
    new (
      ...args: never[]
    ): {
      quill: QuillInstance;
      bindings: Record<string, { handler: KeyHandler }[]>;
    };
  };
  class NoteKeyboard extends Keyboard {
    constructor(...args: never[]) {
      super(...args);
      const { quill } = this;
      this.after("Enter", (format) => {
        // Quill's Undo puts the caret back at `currentRange`.
        quill.history.currentRange = quill.getSelection();
        keepTextStyles(quill, format);
      });
      for (const key of ["Backspace", "Delete"])
        this.after(key, (format) => keepTextStylesOnEmptyLine(quill, format));
      this.afterNativeDeletion((format) =>
        keepTextStylesOnEmptyLine(quill, format),
      );
    }

    private after(key: string, run: (format: Formats) => void) {
      for (const binding of this.bindings[key]) {
        const { handler } = binding;
        binding.handler = (range, context, ...rest) => {
          const result = handler.call(this, range, context, ...rest);
          // Quill tries the next handler after true.
          if (result !== true) run(context.format);
          return result;
        };
      }
    }

    /** The browser itself deletes a word or up to the line's start. */
    private afterNativeDeletion(run: (format: Formats) => void) {
      const { quill } = this;
      let format: Formats = {};
      const isDeletion = (e: Event) =>
        e instanceof InputEvent &&
        !e.isComposing &&
        e.inputType.startsWith("delete");
      quill.root.addEventListener("beforeinput", (e) => {
        if (isDeletion(e)) format = quill.getFormat();
      });
      quill.root.addEventListener("input", (e) => {
        if (isDeletion(e)) run(format);
      });
    }
  }
  Quill.register("modules/keyboard", NoteKeyboard, true);

  const History = Quill.import("modules/history") as {
    new (
      ...args: never[]
    ): {
      quill: QuillInstance;
      stack: { undo: HistoryStep[]; redo: HistoryStep[] };
      cutoff(): void;
      undo(): void;
      redo(): void;
      record(change: unknown, old: unknown): void;
      restoreSelection(item: unknown): void;
    };
  };
  class NoteHistory extends History {
    private isKeepingSelection = false;

    record(change: unknown, old: unknown) {
      const count = this.stack.undo.length;
      super.record(change, old);
      // Quill drops a step that cancels out but keeps its start time.
      if (this.stack.undo.length < count) this.cutoff();
    }

    undo() {
      if (!this.stack.undo.length) return;
      super.undo();
      const edit = this.stack.redo.at(-1);
      if (edit && !this.isKeepingSelection) leaveInlineCode(this.quill, edit);
    }

    redo() {
      const edit = this.stack.redo.at(-1);
      if (!edit) return;
      super.redo();
      leaveInlineCode(this.quill, edit);
    }

    restoreSelection(item: unknown) {
      if (!this.isKeepingSelection) super.restoreSelection(item);
    }

    undoKeepingSelection() {
      this.isKeepingSelection = true;
      try {
        this.undo();
      } finally {
        this.isKeepingSelection = false;
      }
    }
  }
  Quill.register("modules/history", NoteHistory, true);

  /** Browser translation swaps out text nodes, which Quill takes as deleting the text. */
  class KeepUntranslated {
    constructor(quill: QuillInstance) {
      quill.root.setAttribute("translate", "no");
    }
  }
  Quill.register("modules/keepUntranslated", KeepUntranslated, true);

  const Link = Quill.import("formats/link") as {
    PROTOCOL_WHITELIST: string[];
  };
  Link.PROTOCOL_WHITELIST = LINK_PROTOCOLS;

  // Every line takes its direction from its own first letter, so a Hebrew or
  // Arabic line lays out right to left beside English ones. Paragraphs,
  // headings, quotes and list items all inherit Block.create; code stays LTR.
  // Splitting a line clones its node, so the new line keeps the attribute.
  const Block = Quill.import("blots/block") as {
    create(this: { blotName?: string }, value?: unknown): HTMLElement;
  };
  const createBlock = Block.create;
  Block.create = function (value) {
    const node = createBlock.call(this, value);
    if (this.blotName !== "code-block") node.setAttribute("dir", "auto");
    return node;
  };
}

type KeyHandler = (
  this: unknown,
  range: Range,
  context: { format: Formats },
  ...rest: unknown[]
) => unknown;

type HistoryStep = { delta: { ops: Op[] } };

/**
 * Types plain text once Undo or Redo puts the caret after inline code, unless
 * `edit`, what was undone or redone, was typing code.
 */
function leaveInlineCode(quill: QuillInstance, edit: HistoryStep) {
  if (edit.delta.ops.some((op) => op.insert && op.attributes?.code)) return;
  const caret = quill.getSelection();
  if (!caret?.index || caret.length) return;
  const isCode = (index: number) =>
    quill.getText(index, 1) !== "\n" && !!quill.getFormat(index, 1).code;
  if (isCode(caret.index - 1) && !isCode(caret.index))
    quill.format("code", false, "api");
}

function typedFormats(quill: QuillInstance, range: Range): Formats {
  const formats = quill.getFormat(range.index, 1);
  const after = quill.getFormat(range.index + range.length, 1).link;
  if (formats.link && formats.link !== after) delete formats.link;
  return formats;
}

type Op = { insert?: unknown; attributes?: Formats };
type DeltaInstance = {
  ops: Op[];
  length(): number;
  insert(insert: unknown, attributes?: Formats): DeltaInstance;
  retain(length: number, attributes?: Formats): DeltaInstance;
  delete(length: number): DeltaInstance;
  compose(other: DeltaInstance): DeltaInstance;
  concat(other: DeltaInstance): DeltaInstance;
};
type DeltaStatic = new () => DeltaInstance;
type ClipboardQuill = {
  getFormat: (index: number, length?: number) => Formats;
  getLine: (
    index: number,
  ) => [{ length: () => number; formats: () => Formats } | null, number];
  getSelection: () => Range | null;
  updateContents: (delta: DeltaInstance, source: "user") => void;
  setSelection: (index: number, length: number, source: "silent") => void;
  scrollSelectionIntoView: () => void;
  history: { cutoff: () => void };
};

const clearing = (formats: Formats): Formats =>
  Object.fromEntries(Object.keys(formats).map((key) => [key, null]));

const pick = (formats: Formats, keep: (key: string) => boolean): Formats =>
  Object.fromEntries(Object.entries(formats).filter(([key]) => keep(key)));

const lineFormatsOf = (formats: Formats): Formats =>
  pick(formats, (key) => LINE_FORMATS.includes(key));

const plainText = (text: DeltaInstance): string =>
  text.ops
    .map((op) => (typeof op.insert === "string" ? op.insert : ""))
    .join("");

function hasLineKind(delta: DeltaInstance): boolean {
  return delta.ops.some(
    (op) => Object.keys(lineFormatsOf(op.attributes ?? {})).length > 0,
  );
}

/** The pasted lines after the first, which keep the line's alignment too. */
function nextLineOf(line: Formats): Formats {
  const align = line.align ? { align: line.align } : {};
  if (line.list)
    return {
      list: line.list === "checked" ? "unchecked" : line.list,
      ...(line.indent ? { indent: line.indent } : {}),
      ...align,
    };
  return line.blockquote ? { blockquote: true, ...align } : align;
}

function nextLineChange(line: Formats): Formats | null {
  if (line.header) return { header: false };
  if (line.list === "checked") return { list: "unchecked" };
  return null;
}
