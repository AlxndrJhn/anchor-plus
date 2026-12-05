"use client";

import { useRouter } from "next/navigation";
import { type ReactNode, useEffect } from "react";
import { useAuthStore } from "../store";
import { getSafeRedirectUrl } from "../utils/redirect";
import { SessionCheck } from "./session-check";

interface GuestGuardProps {
  children: ReactNode;
}

// A provider sign-in comes back with the server's own "redirect".
function afterSignInUrl() {
  const params = new URLSearchParams(window.location.search);
  const url = getSafeRedirectUrl(
    params.get("redirect") ?? params.get("returnTo"),
    "/notes",
  );
  return url === "/" ? "/notes" : url;
}

export function GuestGuard({ children }: GuestGuardProps) {
  const router = useRouter();
  const isAuthenticated = useAuthStore((state) => state.isAuthenticated);
  const isInitialized = useAuthStore((state) => state.isInitialized);

  useEffect(() => {
    if (isInitialized && isAuthenticated) {
      router.replace(afterSignInUrl());
    }
  }, [isInitialized, isAuthenticated, router]);

  return (
    // Not held for the server's sign-in options: the sign-in form shows at
    // once, and its other ways in join it when they arrive. The register
    // page, which can't start without them, waits for them itself.
    <SessionCheck>{isAuthenticated ? null : children}</SessionCheck>
  );
}
