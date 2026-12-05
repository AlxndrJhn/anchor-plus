// The English messages a first visit needs before the rest: the splash, the
// sign-in pages and errors. They come with the app's first code; the others
// (all of messages/en) load alongside, and the pages that need them wait for
// them (components/layout/all-messages.tsx).
import auth from "@/messages/en/auth.json";
import common from "@/messages/en/common.json";
import errors from "@/messages/en/errors.json";
import layout from "@/messages/en/layout.json";

export const coreMessages = { auth, common, errors, layout };
