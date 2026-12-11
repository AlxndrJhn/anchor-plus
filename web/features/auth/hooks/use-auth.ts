"use client";

import { useMutation, useQuery } from "@tanstack/react-query";
import { HTTPError } from "ky";
import { useCallback } from "react";
import { toast } from "@/components/ui/toast";
import { translate } from "@/lib/i18n";
import { isPageClosing } from "@/lib/page-close";
import { firstName } from "@/lib/utils";
import {
  getMe,
  getRegistrationMode,
  login as loginApi,
  register as registerApi,
  revokeRefreshToken,
  signInWithPasskey,
} from "../api";
import {
  clearAccessToken,
  clearRefreshToken,
  getRefreshToken,
  hasAccessToken,
  useAuthStore,
} from "../store";
import type { LoginCredentials, RegisterCredentials } from "../types";

let recheckTimer: number | undefined;
let checking: Promise<void> | null = null;

function initialize() {
  checking ??= checkSession().finally(() => {
    checking = null;
  });
  return checking;
}

async function checkSession() {
  const { isInitialized, setUser, setInitialized, setUnreachable, logout } =
    useAuthStore.getState();
  if (isInitialized && !useAuthStore.getState().unreachable) return;

  if (!hasAccessToken()) {
    logout();
    return;
  }

  // With a session kept on this device the app starts from what it holds at
  // once, and the server is asked meanwhile: a server that doesn't answer
  // shouldn't hold the app up.
  const keptUser = useAuthStore.getState().user;
  if (keptUser) setInitialized(true);

  // Known to be offline: don't wait for the request's retries to give up.
  if (!navigator.onLine && keptUser) {
    setUnreachable(true);
    window.addEventListener("online", () => void initialize(), { once: true });
    return;
  }

  try {
    // The limit stays 1 for the retry after refreshing the access token.
    const user = await getMe(
      keptUser
        ? { timeout: 5000, retry: { limit: 1, shouldRetry: () => false } }
        : undefined,
    );
    setUnreachable(false);
    setUser(user);
    setInitialized(true);
  } catch (error) {
    if (
      error instanceof HTTPError &&
      (error.response.status === 401 || error.response.status === 403)
    )
      logout();
    // Cut off by a reload: the next page asks again.
    else if (isPageClosing()) return;
    else {
      setUnreachable(true);
      // Offline with a session kept on this device: work from what it holds,
      // and check the session again once the connection is back. The network
      // can be up while the server is not, so also look again now and then.
      if (!(error instanceof HTTPError) && useAuthStore.getState().user) {
        window.addEventListener("online", () => void initialize(), {
          once: true,
        });
        window.clearTimeout(recheckTimer);
        recheckTimer = window.setTimeout(() => void initialize(), 30000);
      }
    }
  }
}

export function useAuth() {
  const {
    user,
    isAuthenticated,
    isInitialized,
    unreachable,
    logout: clearAuth,
  } = useAuthStore();

  const logout = useCallback(async () => {
    let providerSignOutUrl: string | undefined;
    try {
      const result = await revokeRefreshToken(getRefreshToken());
      providerSignOutUrl = result.providerSignOut?.url;
    } catch {
      // Sign out locally anyway.
    }
    if (providerSignOutUrl) {
      // Signs out of the provider too, which sends the browser back to the
      // sign-in page. Until its page replaces this one, the app stays as it
      // is rather than flashing the sign-in page first.
      clearAccessToken();
      clearRefreshToken();
      useAuthStore.persist.clearStorage();
      window.location.assign(providerSignOutUrl);
      return;
    }
    clearAuth({ hasSignedOut: true });
  }, [clearAuth]);

  return {
    user,
    isAuthenticated,
    isInitialized,
    unreachable,
    initialize,
    logout,
  };
}

export function useRegistrationMode() {
  return useQuery({
    queryKey: ["registration-mode"],
    queryFn: getRegistrationMode,
    retryOnMount: false,
  });
}

export function useLogin() {
  const setAuth = useAuthStore((state) => state.setAuth);
  return useMutation({
    mutationFn: (credentials: LoginCredentials) => loginApi(credentials),
    onSuccess: (data) => {
      if (data.access_token && data.refresh_token) {
        setAuth(data.user, data.access_token, data.refresh_token);
        toast.success(
          translate("auth.toasts")("welcomeBack", {
            name: firstName(data.user.name),
          }),
        );
      }
    },
  });
}

export function usePasskeyLogin() {
  const setAuth = useAuthStore((state) => state.setAuth);
  return useMutation({
    mutationFn: signInWithPasskey,
    onSuccess: (data) => {
      if (data.access_token && data.refresh_token) {
        setAuth(data.user, data.access_token, data.refresh_token);
        toast.success(
          translate("auth.toasts")("welcomeBack", {
            name: firstName(data.user.name),
          }),
        );
      }
    },
  });
}

export function useRegister() {
  const setAuth = useAuthStore((state) => state.setAuth);
  return useMutation({
    mutationFn: (credentials: RegisterCredentials) => registerApi(credentials),
    onSuccess: (data) => {
      // A pending account gets no tokens.
      if (data.access_token && data.refresh_token) {
        setAuth(data.user, data.access_token, data.refresh_token);
        toast.success(
          translate("auth.toasts")("welcomeNew", {
            name: firstName(data.user.name),
          }),
        );
      }
    },
  });
}
