"use client";

import { NextIntlClientProvider } from "next-intl";
import {
  createContext,
  type ReactNode,
  useContext,
  useEffect,
  useState,
} from "react";
import { usePreferencesStore } from "@/features/preferences/store";
import { type Locale, resolveLocale } from "./locales";
import {
  loadEnglish,
  loadMessages,
  type Messages,
  setCurrentMessages,
  startingMessages,
} from "./messages";

const timeZone =
  typeof Intl === "undefined"
    ? "UTC"
    : Intl.DateTimeFormat().resolvedOptions().timeZone;

// Fetched at once, alongside the rest of the app's code, not after it.
if (typeof window !== "undefined") loadEnglish().catch(() => {});

/** How long to wait before asking again for messages that failed to load. */
const RETRY_MS = 5000;

const AllMessages = createContext(true);

/**
 * Whether all messages have loaded, not only the core ones the app starts
 * with (./core-messages). Outside I18nProvider, as in tests: yes.
 */
export const useHasAllMessages = () => useContext(AllMessages);

/**
 * Speaks the language chosen in Settings, or the browser's. The page is
 * built in English, so it starts in English and switches once loaded.
 */
export function I18nProvider({ children }: { children: ReactNode }) {
  const preference = usePreferencesStore((s) => s.ui.language);
  const [state, setState] = useState<{
    locale: Locale;
    messages: Messages;
    complete: boolean;
  }>({ locale: "en", messages: startingMessages, complete: false });
  const [attempt, setAttempt] = useState(0);

  // biome-ignore lint/correctness/useExhaustiveDependencies: attempt asks again
  useEffect(() => {
    const locale = resolveLocale(preference);
    let isCurrent = true;
    let retry: number | undefined;
    const inEnglish = () =>
      loadMessages("en").then((messages) => ({
        shown: "en" as Locale,
        messages,
      }));
    loadMessages(locale)
      .then((messages) => ({ shown: locale, messages }))
      // A language that didn't load (offline before it ever did): English.
      .catch(inEnglish)
      .then(
        ({ shown, messages }) => {
          if (!isCurrent) return;
          setCurrentMessages(shown, messages);
          document.documentElement.lang = shown;
          document
            .querySelector('meta[name="description"]')
            ?.setAttribute("content", messages.common.appDescription);
          setState({ locale: shown, messages, complete: true });
        },
        () => {
          // Not even English yet: the pages that need it wait, so ask again.
          if (isCurrent)
            retry = window.setTimeout(() => setAttempt((n) => n + 1), RETRY_MS);
        },
      );
    return () => {
      isCurrent = false;
      window.clearTimeout(retry);
    };
  }, [preference, attempt]);

  return (
    <AllMessages.Provider value={state.complete}>
      <NextIntlClientProvider
        locale={state.locale}
        messages={state.messages}
        timeZone={timeZone}
      >
        {children}
      </NextIntlClientProvider>
    </AllMessages.Provider>
  );
}
