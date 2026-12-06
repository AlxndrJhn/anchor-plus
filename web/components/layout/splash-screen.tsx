"use client";

import { useTranslations } from "next-intl";
import { StatusRing } from "@/components/ui/status-ring";
import { AnchorLogo } from "./anchor-logo";

export function SplashScreen({ checking }: { checking: boolean }) {
  const t = useTranslations("layout.splash");
  return (
    <div
      role="status"
      aria-label={t("loading")}
      className="grid min-h-dvh place-items-center bg-background"
    >
      <div className="relative grid place-items-center">
        <AnchorLogo className="size-11 rounded-[11px] shadow-sm animate-splash" />
        {/* Fades in after 3 s by CSS alone (motion.css), so it also shows
            in the page as built, while a slow connection still brings the
            app's code. */}
        {checking && (
          <p
            data-splash-slow
            className="absolute top-full m-0 mt-5 inline-flex items-center gap-2 whitespace-nowrap text-meta text-muted-foreground"
          >
            <StatusRing turning />
            {t("connecting")}
          </p>
        )}
      </div>
    </div>
  );
}
