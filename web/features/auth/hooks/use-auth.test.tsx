// @vitest-environment jsdom
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { revokeRefreshToken } from "../api";
import { useAuthStore } from "../store";
import { useAuth } from "./use-auth";

vi.mock("../api", () => ({
  getMe: vi.fn(),
  getRegistrationMode: vi.fn(),
  login: vi.fn(),
  register: vi.fn(),
  revokeRefreshToken: vi.fn(),
  signInWithPasskey: vi.fn(),
}));
vi.mock("@/components/ui/toast", () => ({ toast: { success: vi.fn() } }));

const revoke = vi.mocked(revokeRefreshToken);

let latest: ReturnType<typeof useAuth>;
function Probe() {
  latest = useAuth();
  return null;
}

describe("useAuth().logout", () => {
  let host: HTMLDivElement;
  let root: Root;
  const assign = vi.fn();
  const clearAuth = vi.fn();

  beforeEach(() => {
    vi.clearAllMocks();
    vi.stubGlobal("location", { ...window.location, assign });
    useAuthStore.setState({ logout: clearAuth });
    host = document.createElement("div");
    document.body.append(host);
    root = createRoot(host);
    act(() => root.render(<Probe />));
  });

  afterEach(() => {
    act(() => root.unmount());
    host.remove();
    vi.unstubAllGlobals();
  });

  it("signs out here when the session has no provider to sign out of", async () => {
    revoke.mockResolvedValue({});
    await act(() => latest.logout());
    expect(clearAuth).toHaveBeenCalledWith({ hasSignedOut: true });
    expect(assign).not.toHaveBeenCalled();
  });

  it("goes on to the provider's sign-out page when the server says so", async () => {
    revoke.mockResolvedValue({
      providerSignOut: {
        url: "https://id.example.com/logout?id_token_hint=t",
        idTokenHint: "t",
      },
    });
    await act(() => latest.logout());
    expect(assign).toHaveBeenCalledWith(
      "https://id.example.com/logout?id_token_hint=t",
    );
    expect(clearAuth).not.toHaveBeenCalled();
  });

  it("still signs out here when the server can't be reached", async () => {
    revoke.mockRejectedValue(new Error("offline"));
    await act(() => latest.logout());
    expect(clearAuth).toHaveBeenCalledWith({ hasSignedOut: true });
    expect(assign).not.toHaveBeenCalled();
  });
});
