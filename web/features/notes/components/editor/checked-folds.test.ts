import { describe, expect, it } from "vitest";
import {
  carryFolds,
  checkedFoldStyles,
  checkedItemsLabel,
  findCheckedFolds,
} from "./checked-folds";

const open = "unchecked";
const checked = "checked";

describe("findCheckedFolds", () => {
  it("folds the checked items that end each checklist", () => {
    expect(
      findCheckedFolds([null, [open, open, checked, checked], null, [checked]]),
    ).toEqual([
      { checklist: 0, block: 2, first: 3, last: 4, isAllChecked: false },
      { checklist: 1, block: 4, first: 1, last: 1, isAllChecked: true },
    ]);
  });

  it("leaves a checklist with no checked items at its end alone", () => {
    expect(findCheckedFolds([[checked, open]])).toEqual([]);
  });

  it("treats other lists in the same block as the checklist's ends", () => {
    expect(
      findCheckedFolds([[open, checked, "bullet", checked, open, checked]]),
    ).toEqual([
      { checklist: 0, block: 1, first: 2, last: 2, isAllChecked: false },
      { checklist: 1, block: 1, first: 6, last: 6, isAllChecked: false },
    ]);
  });
});

describe("carryFolds", () => {
  const none = () => false;
  const lists = [
    { items: ["a", "b"], isFolded: false },
    { items: ["c", "d"], isFolded: true },
  ];
  const foldsOf = (
    after: string[][],
    before = lists,
    isSaved: (checklist: number) => boolean = none,
  ) => carryFolds(before, after, isSaved).map(({ isFolded }) => isFolded);

  it("starts from what was saved for each list", () => {
    expect(foldsOf([["a"], ["b"], ["c"]], [], (i) => i === 1)).toEqual([
      false,
      true,
      false,
    ]);
  });

  it("stays with a list when one is added or removed above it", () => {
    expect(foldsOf([["new"], ["a", "b"], ["c", "d"]])).toEqual([
      false,
      false,
      true,
    ]);
    expect(foldsOf([["c", "d"]])).toEqual([true]);
  });

  it("opens a new list, also below a folded one", () => {
    expect(foldsOf([["a", "b"], ["c", "d"], ["new"]])).toEqual([
      false,
      true,
      false,
    ]);
  });

  it("follows most of a list's items when one is dragged in", () => {
    expect(foldsOf([["a"], ["b", "c", "d"]])).toEqual([false, true]);
    expect(foldsOf([["c", "a", "b"], ["d"]])).toEqual([false, true]);
  });

  it("goes by place when the text was put in anew", () => {
    expect(foldsOf([["w", "x"], ["y"]])).toEqual([false, true]);
  });
});

describe("checkedFoldStyles", () => {
  const all = () => true;
  const none = () => false;
  const scope = '[data-folds="a"]';
  const folds = [
    { checklist: 0, block: 2, first: 3, last: 5, isAllChecked: false },
  ];

  it("makes room for the row above the first checked item", () => {
    expect(checkedFoldStyles(scope, folds, none)).toBe(
      '[data-folds="a"] .ql-editor > :nth-child(2) > li:nth-child(3){margin-top:var(--fold-row)}',
    );
  });

  it("hides the checked items when folded and keeps the row's room", () => {
    const css = checkedFoldStyles(scope, folds, all);
    expect(css).toContain(
      "li:nth-child(3){margin-top:var(--fold-row);height:0",
    );
    expect(css).toContain("li:nth-child(n+4):nth-child(-n+5){display:none}");
  });

  it("hides the checked items of the folded list alone", () => {
    const css = checkedFoldStyles(
      scope,
      [folds[0], { ...folds[0], checklist: 1, block: 4 }],
      (checklist) => checklist === 1,
    ).split("\n");
    expect(css[0]).not.toContain("display:none");
    expect(css[1]).toContain(":nth-child(4) > li:nth-child(n+4)");
    expect(css[1]).toContain("display:none");
  });

  it("makes room for an add row above an all-checked list's fold row", () => {
    const allChecked = [{ ...folds[0], isAllChecked: true }];
    expect(checkedFoldStyles(scope, allChecked, none, true)).toContain(
      "li:nth-child(3){margin-top:calc(var(--fold-row) * 2)}",
    );
    expect(checkedFoldStyles(scope, allChecked, all, true)).toContain(
      "li:nth-child(3){margin-top:calc(var(--fold-row) * 2);height:0",
    );
    expect(checkedFoldStyles(scope, allChecked, none, false)).toContain(
      "li:nth-child(3){margin-top:var(--fold-row)}",
    );
    expect(checkedFoldStyles(scope, folds, none, true)).toContain(
      "li:nth-child(3){margin-top:var(--fold-row)}",
    );
  });

  it("names the count", () => {
    expect(checkedItemsLabel(1)).toBe("1 checked item");
    expect(checkedItemsLabel(4)).toBe("4 checked items");
  });
});
