import Link from "next/link";
import type * as React from "react";

/**
 * A link to a note's page, never prefetched.
 *
 * The static build has one page for every note (`/notes/new`, see
 * app/(app)/notes/[id]/page.tsx), which the server hands out for each
 * /notes/<id>. Its prefetch data names the note `new`, so Next.js's router
 * never files it under the note the link points to and asks again on every
 * pass: with a list of notes on screen, the same file is fetched for each
 * card about every 50 ms. Prefetching would gain nothing anyway, as every
 * note opens the same page.
 */
export function NoteLink(
  props: Omit<React.ComponentProps<typeof Link>, "prefetch">,
) {
  return <Link {...props} prefetch={false} />;
}
