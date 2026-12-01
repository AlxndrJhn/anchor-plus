// @vitest-environment jsdom
import { act, useState } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { TooltipProvider } from "@/components/ui/tooltip";
import { WithIntl } from "@/lib/i18n/test-utils";
import { SearchField } from "./app-page";
import type { GoToTarget } from "./go-to";

const push = vi.fn();
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));

const targets = vi.hoisted(() => ({ list: [] as GoToTarget[] }));
vi.mock("./go-to", async (actual) => ({
  ...(await actual<typeof import("./go-to")>()),
  useGoToTargets: () => targets.list,
}));

(
  globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
).IS_REACT_ACT_ENVIRONMENT = true;

const archive: GoToTarget = {
  id: "page:archive",
  name: "Archive",
  href: "/archive",
  isTag: false,
};

let root: Root | null = null;
const clicked: string[] = [];

function Search({ initial }: { initial: string }) {
  const [value, setValue] = useState(initial);
  return <SearchField value={value} onChange={setValue} placeholder="Search" />;
}

function render(query: string, notes = ["n1", "n2"]) {
  const host = document.createElement("div");
  document.body.append(host);
  root = createRoot(host);
  act(() =>
    root?.render(
      <WithIntl>
        <TooltipProvider>
          <Search initial={query} />
          <main>
            {notes.map((id) => (
              <div key={id} className="nc" data-flip={id}>
                <a
                  className="nc-link"
                  href={`/notes/${id}`}
                  onClick={(e) => {
                    e.preventDefault();
                    clicked.push(id);
                  }}
                >
                  {id}
                </a>
              </div>
            ))}
          </main>
        </TooltipProvider>
      </WithIntl>,
    ),
  );
  const input = host.querySelector("input") as HTMLInputElement;
  act(() => input.focus());
  return input;
}

function press(input: HTMLInputElement, key: string) {
  act(() => {
    input.dispatchEvent(
      new KeyboardEvent("keydown", { key, bubbles: true, cancelable: true }),
    );
  });
}

const focusedNote = () =>
  (document.activeElement as HTMLElement | null)?.closest<HTMLElement>(".nc")
    ?.dataset.flip;

beforeEach(() => {
  // jsdom lays nothing out: count every element as shown.
  vi.spyOn(HTMLElement.prototype, "getClientRects").mockReturnValue([
    {},
  ] as unknown as DOMRectList);
  HTMLElement.prototype.scrollIntoView = () => {};
  targets.list = [];
  clicked.length = 0;
});

afterEach(() => {
  act(() => root?.unmount());
  root = null;
  document.body.innerHTML = "";
  vi.restoreAllMocks();
});

describe("SearchField keys", () => {
  it("goes down from the field to the first note found", () => {
    const input = render("milk");
    press(input, "ArrowDown");
    expect(focusedNote()).toBe("n1");
  });

  it("opens the first note found with Enter", () => {
    const input = render("milk");
    press(input, "Enter");
    expect(clicked).toEqual(["n1"]);
    expect(focusedNote()).toBe("n1");
  });

  it("still goes to a matching page with Enter", () => {
    targets.list = [archive];
    const input = render("arch");
    press(input, "Enter");
    expect(push).toHaveBeenCalledWith("/archive");
    expect(clicked).toEqual([]);
  });

  it("goes down past the last matching page to the notes", () => {
    targets.list = [archive];
    const input = render("arch");
    press(input, "ArrowDown");
    expect(focusedNote()).toBe("n1");
  });

  it("stays in the field with no notes found", () => {
    const input = render("nothing", []);
    press(input, "ArrowDown");
    press(input, "Enter");
    expect(document.activeElement).toBe(input);
  });

  it("opens nothing with Enter in an empty field", () => {
    const input = render("");
    press(input, "Enter");
    expect(clicked).toEqual([]);
  });
});
