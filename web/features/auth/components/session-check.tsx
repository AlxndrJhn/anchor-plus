"use client";

import { type ReactNode, useEffect } from "react";
import { ServerDownScreen } from "@/components/layout/server-down-screen";
import { SplashScreen } from "@/components/layout/splash-screen";
import { useAuth } from "../hooks/use-auth";

export function SessionCheck({ children }: { children: ReactNode }) {
  const { user, isInitialized, unreachable, initialize } = useAuth();

  useEffect(() => {
    initialize();
  }, [initialize]);

  // With a session kept on this device the app starts offline instead.
  if (unreachable && !isInitialized && !user)
    return <ServerDownScreen onRetry={initialize} />;

  if (!isInitialized) {
    return <SplashScreen checking />;
  }

  return <>{children}</>;
}
