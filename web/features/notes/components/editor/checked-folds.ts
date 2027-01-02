import { translate } from "@/lib/i18n";
import { findCheckedRuns } from "../../quill-checklist";

/** A run of checklist items; bullets or numbers in the same list end it. */
export interface Checklist {
  /** 0-based, among the editor's blocks. */
  block: number;
  /** 0-based, among the list's items. */
  start: number;
  end: number;
}

export interface CheckedFold {
  /** 0-based, among the note's checklists. */
  checklist: number;
  /** 1-based, among the editor's blocks. */
  block: number;
  /** 1-based, among the list's items. */
  first: number;
  last: number;
  /** Every item of the list is checked, so it has no open line to type in. */
  isAllChecked: boolean;
}

export interface ListItem {
  list: string | null;
  indent: number;
}

/** Each list's items, and null for any other block. */
type Blocks = (readonly ListItem[] | null)[];

const isChecklistItem = ({ list }: ListItem) =>
  list === "checked" || list === "unchecked";

export function findChecklists(blocks: Blocks): Checklist[] {
  const checklists: Checklist[] = [];
  blocks.forEach((items, blockIndex) => {
    if (!items) return;
    for (let start = 0; start < items.length; ) {
      if (!isChecklistItem(items[start])) {
        start++;
        continue;
      }
      let end = start;
      while (end + 1 < items.length && isChecklistItem(items[end + 1])) end++;
      checklists.push({ block: blockIndex, start, end });
      start = end + 1;
    }
  });
  return checklists;
}

/** At each nesting level, the checked items that end it fold away. */
export function findCheckedFolds(
  blocks: Blocks,
  checklists = findChecklists(blocks),
): CheckedFold[] {
  return checklists.flatMap(({ block, start, end }, checklist) => {
    const items = (blocks[block] ?? [])
      .slice(start, end + 1)
      .map(({ list, indent }) => ({ indent, isChecked: list === "checked" }));
    const isAllChecked = items.every((item) => item.isChecked);
    return findCheckedRuns(items).map(([first, last], run) => ({
      checklist,
      block: block + 1,
      first: start + first + 1,
      last: start + last + 1,
      // One "Add item" row per list.
      isAllChecked: isAllChecked && run === 0,
    }));
  });
}

export interface TrackedChecklist<Item> {
  items: readonly Item[];
  isFolded: boolean;
}

/**
 * Whether each checklist is folded after a change. A list goes on from the one
 * most of its items were in, or from the one in its place when the text was
 * put in anew. [isSaved] answers for a note that had no checklists yet.
 */
export function carryFolds<Item>(
  before: readonly TrackedChecklist<Item>[],
  after: readonly (readonly Item[])[],
  isSaved: (checklist: number) => boolean,
): TrackedChecklist<Item>[] {
  if (!before.length)
    return after.map((items, i) => ({ items, isFolded: isSaved(i) }));
  const listOf = new Map(
    before.flatMap(({ items }, i) => items.map((item) => [item, i] as const)),
  );
  const origins = after.map((items) => {
    const shared = new Map<number, number>();
    for (const item of items) {
      const list = listOf.get(item);
      if (list !== undefined) shared.set(list, (shared.get(list) ?? 0) + 1);
    }
    let origin: number | undefined;
    for (const [list, count] of shared)
      if (origin === undefined || count > (shared.get(origin) ?? 0))
        origin = list;
    return origin;
  });
  const goneOn = new Set(origins);
  return after.map((items, i) => {
    const origin = origins[i] ?? (goneOn.has(i) ? undefined : i);
    return {
      items,
      isFolded: origin !== undefined && !!before[origin]?.isFolded,
    };
  });
}

/** [canAdd]: an all-checked list gets an "Add item" row above its fold row. */
export function checkedFoldStyles(
  scope: string,
  folds: CheckedFold[],
  isFolded: (checklist: number) => boolean,
  canAdd = false,
): string {
  return folds
    .map(({ checklist, block, first, last, isAllChecked }) => {
      const list = `${scope} .ql-editor > :nth-child(${block}) >`;
      const firstItem = `${list} li:nth-child(${first})`;
      const room =
        canAdd && isAllChecked
          ? "margin-top:calc(var(--fold-row) * 2)"
          : "margin-top:var(--fold-row)";
      if (!isFolded(checklist)) return `${firstItem}{${room}}`;
      return [
        `${firstItem}{${room};height:0;padding-block:0;overflow:hidden;visibility:hidden}`,
        last > first
          ? `${list} li:nth-child(n+${first + 1}):nth-child(-n+${last}){display:none}`
          : "",
      ].join("");
    })
    .join("\n");
}

export const foldCount = (fold: CheckedFold) => fold.last - fold.first + 1;

export const addItemLabel = () => translate("editor.checklist")("addItem");

export const checkedItemsLabel = (count: number) =>
  translate("editor.checklist")("checkedItems", { count });
