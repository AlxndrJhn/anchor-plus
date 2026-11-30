// @vitest-environment jsdom
import { act } from "react";
import { createRoot } from "react-dom/client";
import { describe, expect, it, vi } from "vitest";
import { NoteLink } from "./note-link";

// React's act() warns without it.
(
  globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
).IS_REACT_ACT_ENVIRONMENT = true;

const linkProps = vi.hoisted(() => [] as Record<string, unknown>[]);
vi.mock("next/link", () => ({
  default: (props: Record<string, unknown>) => {
    linkProps.push(props);
    return <a href={String(props.href)}>{props.children as string}</a>;
  },
}));

describe("NoteLink", () => {
  it("never prefetches the note's page", () => {
    const host = document.createElement("div");
    const root = createRoot(host);
    act(() =>
      root.render(
        // A caller can't turn it back on, even past the types.
        <NoteLink href="/notes/abc" {...{ prefetch: true }}>
          Open
        </NoteLink>,
      ),
    );
    expect(host.querySelector("a")?.getAttribute("href")).toBe("/notes/abc");
    expect(linkProps.at(-1)?.prefetch).toBe(false);
    act(() => root.unmount());
  });
});
