"use client";

import dynamic from "next/dynamic";
import { useTranslations } from "next-intl";
import { type ReactNode, useSyncExternalStore } from "react";
import { Brand } from "@/components/layout/brand";
import { LegalNotice } from "@/components/layout/legal-notice";
import { Toaster } from "@/components/ui/toast";

// The art panel shows from Tailwind's lg breakpoint up (max-lg:hidden).
const WIDE_QUERY = "(width >= 64rem)";
const watchWidth = (onChange: () => void) => {
  const query = window.matchMedia(WIDE_QUERY);
  query.addEventListener("change", onChange);
  return () => query.removeEventListener("change", onChange);
};
const isWide = () => window.matchMedia(WIDE_QUERY).matches;

// Fetched only where the panel shows: a phone's first visit skips it.
const AuthCollage = dynamic(() => import("./auth-collage"), { ssr: false });

export function AuthShell({ children }: { children: ReactNode }) {
  const t = useTranslations("auth.authShell");
  const wide = useSyncExternalStore(watchWidth, isWide, () => false);
  return (
    <div className="grid min-h-dvh grid-cols-[minmax(0,1fr)_minmax(0,1.05fr)] bg-card max-lg:grid-cols-1">
      <main className="grid content-center justify-items-center overflow-auto p-8 max-md:content-start max-md:px-6 max-md:pt-12">
        <div className="grid w-[min(360px,100%)] gap-5">
          <Brand className="justify-self-start" isBurstOnShow />
          {children}
          <LegalNotice />
        </div>
      </main>
      <div
        aria-hidden
        inert
        className="auth-art relative grid content-end overflow-hidden bg-sidebar p-10 max-lg:hidden"
      >
        {wide && <AuthCollage />}
        <div className="relative grid gap-1">
          <b className="font-bold font-serif text-[26px] leading-[1.2] tracking-[-.01em]">
            {t("tagline")}
          </b>
          <span className="max-w-[40ch] text-muted-foreground text-ui">
            {t("taglineText")}
          </span>
        </div>
      </div>
      {/* For "Account deleted", said on the way out. */}
      <Toaster />
    </div>
  );
}
