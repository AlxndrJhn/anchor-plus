import Delta from "quill-delta";
import { describe, expect, it } from "vitest";
import type { QuillOp } from "../../quill";
import {
  deltaToLines,
  getLineText,
  indentOf,
  isCheckedLine,
} from "../../quill-lines";
import {
  carryFolds,
  checkedFoldStyles,
  checkedItemsLabel,
  findCheckedFolds,
  foldCount,
  type ListItem,
} from "./checked-folds";
import { planChecklistSort } from "./checklist-sort";

const open = "unchecked";
const checked = "checked";

const flat = (...lists: string[]): ListItem[] =>
  lists.map((list) => ({ list, indent: 0 }));

/** An item as "  [x]Eggs", with two spaces for each level. */
const itemOps = (item: string): QuillOp[] => {
  const [, spaces, mark, text] = /^( *)\[(.)\](.*)$/.exec(item) ?? [];
  const indent = spaces.length / 2;
  return [
    { insert: text },
    {
      insert: "\n",
      attributes: {
        list: mark === "x" ? checked : open,
        ...(indent && { indent }),
      },
    },
  ];
};

/** What a folded note shows: its items, and "> 2" for a row of two. */
function shown(ops: QuillOp[]) {
  const lines = deltaToLines(ops);
  const folds = findCheckedFolds([
    lines.map((line) => ({
      list: line.newlineOp.attributes?.list as string,
      indent: indentOf(line),
    })),
  ]);
  return lines.flatMap((line, index) => {
    const at = index + 1;
    const level = "  ".repeat(indentOf(line));
    const fold = folds.find(({ first, last }) => first <= at && at <= last);
    if (fold) return fold.first === at ? [`${level}> ${foldCount(fold)}`] : [];
    return [`${level}[${isCheckedLine(line) ? "x" : " "}]${getLineText(line)}`];
  });
}

const folded = (...items: string[]) => shown(items.flatMap(itemOps));

describe("findCheckedFolds", () => {
  it("folds the checked items that end each checklist", () => {
    expect(
      findCheckedFolds([
        null,
        flat(open, open, checked, checked),
        null,
        flat(checked),
      ]),
    ).toEqual([
      { checklist: 0, block: 2, first: 3, last: 4, isAllChecked: false },
      { checklist: 1, block: 4, first: 1, last: 1, isAllChecked: true },
    ]);
  });

  it("leaves a checklist with no checked items at its end alone", () => {
    expect(findCheckedFolds([flat(checked, open)])).toEqual([]);
  });

  it("treats other lists in the same block as the checklist's ends", () => {
    expect(
      findCheckedFolds([flat(open, checked, "bullet", checked, open, checked)]),
    ).toEqual([
      { checklist: 0, block: 1, first: 2, last: 2, isAllChecked: false },
      { checklist: 1, block: 1, first: 6, last: 6, isAllChecked: false },
    ]);
  });

  it("folds each item's checked sub-items under a row of their own", () => {
    expect(
      folded(
        "[ ]Trip",
        "  [ ]Bags",
        "  [x]Shoes",
        "  [x]Coat",
        "[ ]Home",
        "  [x]Plants",
        "[x]Tickets",
        "  [x]Print",
      ),
    ).toEqual(["[ ]Trip", "  [ ]Bags", "  > 2", "[ ]Home", "  > 1", "> 2"]);
  });

  it("shows a checked item with open sub-items and folds the rest", () => {
    expect(
      folded("[x]Trip", "  [ ]Bags", "    [x]Tag", "  [x]Shoes", "[x]Tickets"),
    ).toEqual(["[x]Trip", "  [ ]Bags", "    > 1", "  > 1", "> 1"]);
  });

  it("folds the checked items above a shallower one", () => {
    expect(folded("  [ ]Bags", "  [x]Coat", "[ ]Home", "[x]Bank")).toEqual([
      "  [ ]Bags",
      "  > 1",
      "[ ]Home",
      "> 1",
    ]);
  });

  it("keeps sub-items folded in a checked item above open ones", () => {
    expect(folded("[x]Trip", "  [x]Bags", "[ ]Home")).toEqual([
      "[x]Trip",
      "  > 1",
      "[ ]Home",
    ]);
  });
});

describe("a folded checklist with sub-items", () => {
  it("never brings checked items back into view as others are ticked", () => {
    let ops = [
      "[ ]Trip",
      "  [ ]Bags",
      "  [ ]Shoes",
      "  [ ]Coat",
      "[x]Tickets",
      "[x]Hotel",
      "[x]Bank",
    ].flatMap(itemOps);
    const toggle = (text: string) => {
      const lines = deltaToLines(ops);
      const at = lines.findIndex((line) => getLineText(line) === text);
      const list = isCheckedLine(lines[at]) ? open : checked;
      lines[at].newlineOp.attributes = {
        ...lines[at].newlineOp.attributes,
        list,
      };
      const contents = lines.flatMap((line) => [
        ...line.contentOps,
        line.newlineOp,
      ]);
      const plan = planChecklistSort({ ops: contents }, [at]);
      ops = new Delta(contents as never).compose(
        new Delta((plan?.delta.ops ?? []) as never),
      ).ops as QuillOp[];
      return shown(ops);
    };

    expect(toggle("Coat")).toEqual([
      "[ ]Trip",
      "  [ ]Bags",
      "  [ ]Shoes",
      "  > 1",
      "> 3",
    ]);
    expect(toggle("Shoes")).toEqual(["[ ]Trip", "  [ ]Bags", "  > 2", "> 3"]);
    expect(toggle("Trip")).toEqual(["[x]Trip", "  [ ]Bags", "  > 2", "> 3"]);
    expect(toggle("Bags")).toEqual(["> 7"]);
    expect(toggle("Trip")).toEqual(["[ ]Trip", "  > 3", "> 3"]);
    expect(toggle("Hotel")).toEqual(["[ ]Trip", "  > 3", "[ ]Hotel", "> 2"]);
    expect(toggle("Hotel")).toEqual(["[ ]Trip", "  > 3", "> 3"]);
    expect(toggle("Bags")).toEqual(["[ ]Trip", "  [ ]Bags", "  > 2", "> 3"]);
    expect(toggle("Trip")).toEqual(["[x]Trip", "  [ ]Bags", "  > 2", "> 3"]);
  });
});

describe("a list checked throughout, with sub-items", () => {
  it("offers one Add item row", () => {
    const items = [
      { list: checked, indent: 1 },
      { list: checked, indent: 0 },
    ];
    expect(
      findCheckedFolds([items]).map(({ isAllChecked }) => isAllChecked),
    ).toEqual([true, false]);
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
