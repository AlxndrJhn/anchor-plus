// The backend in the browser, for the builds served without a server (see
// ./mode). Loaded by ./install only in those builds, so a normal build's
// first page doesn't fetch it, nor the demo notes.

import { welcome } from "@/lib/demo/demos";
import { buildData } from "@/lib/demo/seed";
import { browserStorage, memoryStorage } from "./db";
import { isDemo } from "./mode";
import { LocalServer } from "./server";

let server: LocalServer | null = null;

export function localServer(): LocalServer {
  server ??= new LocalServer(
    isDemo ? memoryStorage(() => buildData(welcome)) : browserStorage(),
  );
  return server;
}
