// @vitest-environment jsdom
import { HTTPError } from "ky";
import { act } from "react";
import { createRoot, type Root } from "react-dom/client";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { exchangeOidcCode } from "../api";
import { useAuthStore } from "../store";
import type { OidcExchangeResponse } from "../types";
import { useOidcCallback } from "./use-oidc";

const replace = vi.fn();
let params = new URLSearchParams();
vi.mock("next/navigation", () => ({
  useRouter: () => ({ replace }),
  useSearchParams: () => params,
}));
vi.mock("../api", () => ({
  exchangeOidcCode: vi.fn(),
  getOidcConfig: vi.fn(),
}));
vi.mock("@/components/ui/toast", () => ({ toast: { success: vi.fn() } }));

const exchange = vi.mocked(exchangeOidcCode);

/** A refusal as the server sends it. */
const refused = (status: number, code: string) => {
  const error = new HTTPError(
    new Response(null, { status }),
    new Request("http://localhost/api/auth/oidc/exchange", { method: "POST" }),
    {} as never,
  );
  return Object.assign(error, { data: { code } });
};

const session = {
  access_token: "access",
  refresh_token: "refresh",
  user: { id: "u1", name: "Pat Doe", email: "pat@example.com" },
  redirectUrl: "/notes",
} as unknown as OidcExchangeResponse;

let latest: ReturnType<typeof useOidcCallback>;
function Probe() {
  latest = useOidcCallback();
  return null;
}

describe("useOidcCallback", () => {
  let host: HTMLDivElement;
  let root: Root;
  const setAuth = vi.fn();

  beforeEach(() => {
    vi.clearAllMocks();
    params = new URLSearchParams("code=one-time&redirect=%2Fnotes");
    useAuthStore.setState({ setAuth, setInitialized: vi.fn() });
    host = document.createElement("div");
    document.body.append(host);
    root = createRoot(host);
  });
  afterEach(async () => {
    await act(async () => root.unmount());
    host.remove();
  });

  const mount = () => act(async () => root.render(<Probe />));

  it("signs straight in when no code is needed", async () => {
    exchange.mockResolvedValueOnce(session);
    await mount();
    expect(exchange).toHaveBeenCalledWith("one-time");
    expect(setAuth).toHaveBeenCalledWith(session.user, "access", "refresh");
    expect(latest.needsCode).toBe(false);
  });

  it("asks for the authenticator code, then finishes with it", async () => {
    exchange.mockRejectedValueOnce(refused(401, "TWO_STEP_REQUIRED"));
    await mount();
    expect(latest.needsCode).toBe(true);
    expect(latest.failure).toBeNull();
    expect(setAuth).not.toHaveBeenCalled();
    // The one-time code leaves the address bar; where to go next stays.
    expect(replace).toHaveBeenCalledWith("/login?redirect=%2Fnotes");

    exchange.mockRejectedValueOnce(refused(401, "TWO_STEP_CODE_WRONG"));
    await act(async () => latest.submitCode("000000"));
    expect(latest.needsCode).toBe(true);
    expect(latest.codeError).not.toBeNull();

    exchange.mockResolvedValueOnce(session);
    await act(async () => latest.submitCode("123456"));
    expect(exchange).toHaveBeenLastCalledWith("one-time", "123456");
    expect(setAuth).toHaveBeenCalledWith(session.user, "access", "refresh");
    expect(latest.needsCode).toBe(false);
  });

  it("starts over when the sign-in ran out meanwhile", async () => {
    exchange.mockRejectedValueOnce(refused(401, "TWO_STEP_REQUIRED"));
    await mount();
    exchange.mockRejectedValueOnce(refused(400, "OIDC_LOGIN_CODE_INVALID"));
    await act(async () => latest.submitCode("123456"));
    expect(latest.needsCode).toBe(false);
    expect(latest.failure).toMatchObject({
      by: "server",
      status: 400,
      code: "OIDC_LOGIN_CODE_INVALID",
    });
  });
});
