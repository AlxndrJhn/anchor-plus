"use client";

import { useQuery } from "@tanstack/react-query";
import { HTTPError } from "ky";
import { useRouter, useSearchParams } from "next/navigation";
import { useCallback, useEffect, useRef, useState } from "react";
import { toast } from "@/components/ui/toast";
import { errorCodeOf } from "@/lib/api/error-code";
import { translate } from "@/lib/i18n";
import { firstName } from "@/lib/utils";
import { exchangeOidcCode, getOidcConfig } from "../api";
import { useAuthStore } from "../store";
import type { OidcConfig, OidcExchangeResponse } from "../types";
import { getSafeRedirectUrl } from "../utils/redirect";
import { isTwoStepRequired } from "../utils/sign-in-error";
import { FIRST_PROVIDER_ID } from "../utils/sign-in-providers";

/**
 * The server's sign-in options as last seen on this device: the sign-in page
 * shows at once, before the server answers, so a server that takes only its
 * provider shows that from the start on later visits.
 */
const OIDC_CONFIG_KEY = "oidc-config";

function keptOidcConfig(): OidcConfig | undefined {
  try {
    const kept = localStorage.getItem(OIDC_CONFIG_KEY);
    return kept ? (JSON.parse(kept) as OidcConfig) : undefined;
  } catch {
    return undefined;
  }
}

async function fetchOidcConfig(): Promise<OidcConfig> {
  const config = await getOidcConfig();
  try {
    localStorage.setItem(OIDC_CONFIG_KEY, JSON.stringify(config));
  } catch {
    // Only for showing the right options before the server answers.
  }
  return config;
}

export function useOidcConfig() {
  return useQuery<OidcConfig>({
    queryKey: ["oidc-config"],
    queryFn: fetchOidcConfig,
    placeholderData: keptOidcConfig,
    retry: false,
    retryOnMount: false,
    staleTime: 5 * 60 * 1000, // Consider fresh for 5 minutes
  });
}

/** The provider the last sign-in went to, to offer it again if it fails. */
const LAST_PROVIDER_KEY = "oidc-last-provider";

export function lastSignInProvider(): string | null {
  try {
    return sessionStorage.getItem(LAST_PROVIDER_KEY);
  } catch {
    return null;
  }
}

export function useOidcLogin() {
  return {
    initiate: (redirectUrl?: string, providerId?: string) => {
      const url = new URL("/api/auth/oidc/initiate", window.location.origin);
      if (redirectUrl) {
        url.searchParams.set("redirect", getSafeRedirectUrl(redirectUrl));
      }
      // The first provider is the server's default, so older servers work.
      if (providerId && providerId !== FIRST_PROVIDER_ID) {
        url.searchParams.set("provider", providerId);
      }
      try {
        sessionStorage.setItem(
          LAST_PROVIDER_KEY,
          providerId ?? FIRST_PROVIDER_ID,
        );
      } catch {
        // Only for offering the same provider again.
      }
      window.location.href = url.toString();
    },
  };
}

/** status is 0 when the server couldn't be reached. */
export type ProviderSignInFailure =
  | { by: "provider"; message: string }
  | { by: "server"; status: number; message: string; code?: string };

const failureOf = (err: unknown): ProviderSignInFailure => ({
  by: "server",
  status: err instanceof HTTPError ? err.response.status : 0,
  message: err instanceof Error ? err.message : "",
  code: errorCodeOf(err),
});

/**
 * Handles the OIDC callback: ?code=...&redirect=... (no JWT in the URL). When
 * the account has an authenticator app, [needsCode] turns true: the page asks
 * for its code and hands it to [submitCode], which finishes the sign-in.
 */
export function useOidcCallback() {
  const searchParams = useSearchParams();
  const router = useRouter();
  const { setAuth, setInitialized } = useAuthStore();
  const processedRef = useRef(false);
  const [isProcessing, setIsProcessing] = useState(
    () => searchParams.has("code") && !searchParams.has("error"),
  );
  const [failure, setFailure] = useState<ProviderSignInFailure | null>(null);
  // The one-time code, kept while the authenticator app's code is asked for.
  const [pendingCode, setPendingCode] = useState<string | null>(null);
  const [codeError, setCodeError] = useState<Error | null>(null);
  const [isSubmittingCode, setIsSubmittingCode] = useState(false);

  const signedIn = useCallback(
    (result: OidcExchangeResponse) => {
      // GuestGuard navigates once signed in.
      setAuth(result.user, result.access_token, result.refresh_token);
      setInitialized(true);
      toast.success(
        translate("auth.toasts")("welcomeBack", {
          name: firstName(result.user.name),
        }),
      );
    },
    [setAuth, setInitialized],
  );

  useEffect(() => {
    const code = searchParams.get("code");
    const error = searchParams.get("error");
    const status = searchParams.get("status");

    if (error) {
      if (!processedRef.current) {
        processedRef.current = true;
        setFailure(
          status
            ? {
                by: "server",
                status: Number(status),
                message: error,
                code: searchParams.get("error_code") ?? undefined,
              }
            : { by: "provider", message: error },
        );
        router.replace("/login");
      }
      return;
    }

    if (code && !processedRef.current) {
      processedRef.current = true;
      const redirect = searchParams.get("redirect");
      exchangeOidcCode(code)
        .then(signedIn)
        .catch((err: unknown) => {
          if (err instanceof Error && isTwoStepRequired(err)) {
            setPendingCode(code);
            // Off the address bar; where to go afterwards stays for GuestGuard.
            router.replace(
              redirect
                ? `/login?redirect=${encodeURIComponent(redirect)}`
                : "/login",
            );
            return;
          }
          setFailure(failureOf(err));
          router.replace("/login");
        })
        .finally(() => {
          setIsProcessing(false);
        });
    }
  }, [searchParams, router, signedIn]);

  const submitCode = (totp: string) => {
    if (!pendingCode || isSubmittingCode) return;
    setIsSubmittingCode(true);
    setCodeError(null);
    exchangeOidcCode(pendingCode, totp)
      .then((result) => {
        setPendingCode(null);
        signedIn(result);
      })
      .catch((err: unknown) => {
        const error = err instanceof Error ? err : new Error(String(err));
        // A wrong code, or too many: the sign-in waits for another try.
        if (
          isTwoStepRequired(error) ||
          (err instanceof HTTPError && err.response.status === 429)
        ) {
          setCodeError(error);
          return;
        }
        // Most likely the sign-in ran out: start again from the provider.
        setPendingCode(null);
        setFailure(failureOf(err));
      })
      .finally(() => setIsSubmittingCode(false));
  };

  return {
    isProcessing,
    failure,
    clearFailure: () => setFailure(null),
    needsCode: pendingCode !== null,
    submitCode,
    isSubmittingCode,
    codeError,
    clearCodeError: () => setCodeError(null),
    cancelCode: () => {
      setPendingCode(null);
      setCodeError(null);
    },
  };
}
