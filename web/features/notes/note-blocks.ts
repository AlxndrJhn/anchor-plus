import { orderedPreviewMarker, parseStoredContent } from "./quill";
import {
  type Alignment,
  alignmentOf,
  deltaToLines,
  indentOf,
} from "./quill-lines";
import { isFont, isHexColor } from "./text-style";

export interface InlineRun {
  text: string;
  bold?: boolean;
  italic?: boolean;
  underline?: boolean;
  strike?: boolean;
  code?: boolean;
  link?: string;
  /** A highlight name (yellow, green, blue, pink, purple) or "#rrggbb". */
  highlight?: string;
  /** A text colour, "#rrggbb". */
  color?: string;
  /** "serif" or "monospace". */
  font?: string;
}

type BlockType =
  | "p"
  | "h1"
  | "h2"
  | "h3"
  | "check"
  | "bullet"
  | "ordered"
  | "quote"
  | "code";

export interface NoteBlock {
  type: BlockType;
  level: number;
  runs: InlineRun[];
  done?: boolean;
  /** A checklist item's line in the note, for ticking it from a card. */
  line?: number;
  /** An ordered item's marker: “1.”, “a.”, “i.”. */
  marker?: string;
  /** Set when not left; never on code. */
  align?: Exclude<Alignment, "left">;
}

const HEADERS: Record<number, BlockType> = { 1: "h1", 2: "h2", 3: "h3" };

function runsOf(
  ops: { insert?: unknown; attributes?: Record<string, unknown> }[],
): InlineRun[] {
  const runs: InlineRun[] = [];
  for (const op of ops) {
    if (typeof op.insert !== "string" || !op.insert) continue;
    const attrs = op.attributes ?? {};
    runs.push({
      text: op.insert,
      bold: attrs.bold === true || undefined,
      italic: attrs.italic === true || undefined,
      underline: attrs.underline === true || undefined,
      strike: attrs.strike === true || undefined,
      code: attrs.code === true || undefined,
      link: typeof attrs.link === "string" ? attrs.link : undefined,
      highlight:
        typeof attrs.highlight === "string" ? attrs.highlight : undefined,
      color: isHexColor(attrs.color) ? attrs.color : undefined,
      font: isFont(attrs.font) ? attrs.font : undefined,
    });
  }
  return runs;
}

export function blockTypeOf(attrs: Record<string, unknown>): BlockType {
  if (attrs["code-block"]) return "code";
  if (typeof attrs.header === "number" && HEADERS[attrs.header])
    return HEADERS[attrs.header];
  if (attrs.blockquote) return "quote";
  if (attrs.list === "checked" || attrs.list === "unchecked") return "check";
  if (attrs.list === "bullet") return "bullet";
  if (attrs.list === "ordered") return "ordered";
  return "p";
}

export class ListCounter {
  private readonly counts = new Map<number, number>();

  /** The line's number, or 0 when it has none. */
  next(type: BlockType, level: number) {
    // A list goes on past a quote or code between its items.
    if (type === "quote" || type === "code") return 0;
    const isListItem =
      type === "check" || type === "bullet" || type === "ordered";
    for (const depth of [...this.counts.keys()])
      if (!isListItem || depth > level) this.counts.delete(depth);
    if (type !== "ordered") return 0;
    const count = (this.counts.get(level) ?? 0) + 1;
    this.counts.set(level, count);
    return count;
  }

  nextMarker({ type, level }: NoteBlock) {
    const count = this.next(type, level);
    return count ? orderedPreviewMarker(count, level) : undefined;
  }
}

/** One block per line, except code lines join into one. */
export function deltaToBlocks(content: string | null | undefined): NoteBlock[] {
  const lines = deltaToLines(parseStoredContent(content).ops);
  const blocks: NoteBlock[] = [];
  const counter = new ListCounter();
  for (const [lineIndex, line] of lines.entries()) {
    const attrs = line.newlineOp.attributes ?? {};
    const level = indentOf(line);
    const runs = runsOf(line.contentOps);
    const alignment = alignmentOf(attrs.align);
    const align = alignment === "left" ? undefined : alignment;
    const type = blockTypeOf(attrs);

    if (type === "code") {
      const last = blocks[blocks.length - 1];
      const text = runs.map((run) => run.text).join("");
      if (last?.type === "code") last.runs.push({ text: `\n${text}` });
      else blocks.push({ type, level: 0, runs: [{ text }] });
      continue;
    }
    const block: NoteBlock = {
      type,
      level,
      runs,
      done: type === "check" ? attrs.list === "checked" : undefined,
      line: type === "check" ? lineIndex : undefined,
      ...(align && { align }),
    };
    const marker = counter.nextMarker(block);
    blocks.push(marker ? { ...block, marker } : block);
  }
  return blocks;
}

export interface DoneRow {
  type: "done";
  count: number;
  isAll: boolean;
}

export function foldTickedItems(blocks: NoteBlock[]): (NoteBlock | DoneRow)[] {
  const rows: (NoteBlock | DoneRow)[] = [];
  let ticked = 0;
  let open = 0;
  const endList = () => {
    if (ticked) rows.push({ type: "done", count: ticked, isAll: open === 0 });
    ticked = 0;
    open = 0;
  };
  for (const block of blocks) {
    if (block.type !== "check") endList();
    else if (block.done) {
      ticked++;
      continue;
    } else open++;
    rows.push(block);
  }
  endList();
  return rows;
}

export function cardCodeLines(code: string, max: number) {
  const lines = code.split("\n");
  let start = 0;
  let end = lines.length;
  while (start < end && !lines[start].trim()) start++;
  while (end > start && !lines[end - 1].trim()) end--;
  return {
    lines: lines.slice(start, Math.min(end, start + max)),
    isCut: end - start > max,
  };
}
