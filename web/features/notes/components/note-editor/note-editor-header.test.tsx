// @vitest-environment jsdom
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, describe, expect, it, vi } from "vitest";
import { TooltipProvider } from "@/components/ui/tooltip";
import { WithIntl } from "@/lib/i18n/test-utils";
import { NoteEditorHeader } from "./note-editor-header";

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn() }),
}));
// The wide bar, as on a computer.
vi.mock("@/lib/hooks/use-is-phone", () => ({ useIsPhone: () => false }));

(
  globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }
).IS_REACT_ACT_ENVIRONMENT = true;

let root: Root | null = null;

const noop = () => {};
const baseProps = {
  saveState: "new" as const,
  onRetrySave: noop,
  onBack: noop,
  canSetReminder: true,
  isOwner: true,
  canViewHistory: true,
  isPinned: false,
  isArchived: false,
  background: null,
  reminder: null,
  sharedWithCount: 0,
  onTogglePin: noop,
  onBackground: noop,
  onPreviewBackground: noop,
  onReminder: noop,
  onShare: noop,
  onHistory: noop,
  lock: null,
  onLock: noop,
  onRemoveLock: noop,
  onSend: noop,
  onPrint: noop,
  onArchive: noop,
  onUnarchive: noop,
  onTrash: noop,
  checkboxes: null,
  onCheckboxes: noop,
};

type Props = React.ComponentProps<typeof NoteEditorHeader>;

function render(props: Partial<Props>) {
  const tree = (
    <WithIntl>
      <TooltipProvider>
        <NoteEditorHeader {...(baseProps as unknown as Props)} {...props} />
      </TooltipProvider>
    </WithIntl>
  );
  if (root) {
    act(() => root?.render(tree));
    return;
  }
  const host = document.createElement("div");
  document.body.append(host);
  root = createRoot(host);
  act(() => root?.render(tree));
}

const barButtons = () =>
  [...document.querySelectorAll<HTMLButtonElement>(".ed-head-r button")].map(
    (button) => button.getAttribute("aria-label"),
  );

afterEach(() => {
  act(() => root?.unmount());
  root = null;
  document.body.innerHTML = "";
});

describe("NoteEditorHeader", () => {
  it("keeps the same bar when a new note is first saved", () => {
    render({ saved: false, isNew: true });
    const before = barButtons();
    expect(before).toEqual(
      expect.arrayContaining(["Pin", "Archive", "Move to trash"]),
    );

    render({ saved: true, isNew: false, saveState: "saved" });
    expect(barButtons()).toEqual(before);
  });

  it("brings in no button with a pop once the note is saved", () => {
    render({ saved: false, isNew: true });
    render({ saved: true, isNew: false, saveState: "saved" });
    expect(document.querySelector(".ed-head-r .after-save")).toBeNull();
  });
});
