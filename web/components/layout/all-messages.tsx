"use client";

import type { ReactNode } from "react";
import { useHasAllMessages } from "@/lib/i18n/provider";
import { SplashScreen } from "./splash-screen";

/**
 * Shows its pages once all messages have loaded: the app starts with only
 * the sign-in pages' (lib/i18n/core-messages), so a first visit there
 * doesn't wait for the rest.
 */
export function AllMessages({ children }: { children: ReactNode }) {
  return useHasAllMessages() ? children : <SplashScreen checking />;
}
