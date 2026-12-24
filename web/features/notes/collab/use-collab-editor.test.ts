// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { CollabPeer } from "./session";
import { CursorLayer } from "./use-collab-editor";

describe("CursorLayer", () => {
  const container = document.createElement("div");
  const quill = {
    container,
    root: container,
    getLength: () => 20,
    getBounds: () => ({ left: 0, top: 0, width: 5, height: 16 }),
    getLines: () => [],
  };
  let layer: CursorLayer;

  const peer = (id: string, idleMs: number): CollabPeer => ({
    id,
    name: `name-${id}`,
    canEdit: true,
    index: 3,
    length: 0,
    rev: 0,
    activeAt: Date.now() - idleMs,
  });
  const carets = () =>
    [...container.querySelectorAll<HTMLElement>("[data-collab-caret]")].map(
      (caret) => caret.dataset.collabCaret,
    );

  beforeEach(() => {
    vi.useFakeTimers();
    vi.stubGlobal(
      "ResizeObserver",
      class {
        observe() {}
        disconnect() {}
      },
    );
    layer = new CursorLayer(quill as never);
  });

  afterEach(() => {
    layer.destroy();
    vi.unstubAllGlobals();
    vi.useRealTimers();
  });

  it("shows a name for 2.5 s and a caret for 10 s", () => {
    layer.setPeers([peer("a", 0)]);
    expect(container.textContent).toBe("name-a");
    vi.advanceTimersByTime(2_500);
    expect(container.textContent).toBe("");
    vi.advanceTimersByTime(7_499);
    expect(carets()).toEqual(["a"]);
    vi.advanceTimersByTime(1);
    expect(carets()).toEqual([]);
    expect(vi.getTimerCount()).toBe(0);
  });

  it("leaves out who was idle already, and brings them back when they move", () => {
    layer.setPeers([peer("a", 60_000), peer("b", 6_000)]);
    expect(carets()).toEqual(["b"]);
    vi.advanceTimersByTime(4_000);
    expect(carets()).toEqual([]);
    layer.setPeers([peer("a", 0), peer("b", 10_000)]);
    expect(carets()).toEqual(["a"]);
  });
});
