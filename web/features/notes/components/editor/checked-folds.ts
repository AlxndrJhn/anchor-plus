import { translate } from "@/lib/i18n";

export interface CheckedFold {
  /** 1-based, among the editor's blocks. */
  block: number;
  /** 1-based, among the list's items. */
  first: number;
  last: number;
  /** Every item of the list is checked, so it has no open line to type in. */
  isAllChecked: boolean;
}

/** [blocks]: each list's item states (`data-list`), and null for any other block. */
export function findCheckedFolds(
  blocks: (readonly (string | null)[] | null)[],
): CheckedFold[] {
  const folds: CheckedFold[] = [];
  const isChecklist = (state: string | null) =>
    state === "checked" || state === "unchecked";
  blocks.forEach((items, blockIndex) => {
    if (!items) return;
    for (let start = 0; start < items.length; ) {
      if (!isChecklist(items[start])) {
        start++;
        continue;
      }
      let end = start;
      while (end + 1 < items.length && isChecklist(items[end + 1])) end++;
      let firstChecked = end + 1;
      while (firstChecked > start && items[firstChecked - 1] === "checked")
        firstChecked--;
      if (firstChecked <= end)
        folds.push({
          block: blockIndex + 1,
          first: firstChecked + 1,
          last: end + 1,
          isAllChecked: firstChecked === start,
        });
      start = end + 1;
    }
  });
  return folds;
}

/** [canAdd]: an all-checked list gets an "Add item" row above its fold row. */
export function checkedFoldStyles(
  scope: string,
  folds: CheckedFold[],
  isFolded: boolean,
  canAdd = false,
): string {
  return folds
    .map(({ block, first, last, isAllChecked }) => {
      const list = `${scope} .ql-editor > :nth-child(${block}) >`;
      const firstItem = `${list} li:nth-child(${first})`;
      const room =
        canAdd && isAllChecked
          ? "margin-top:calc(var(--fold-row) * 2)"
          : "margin-top:var(--fold-row)";
      if (!isFolded) return `${firstItem}{${room}}`;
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
