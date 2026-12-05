// Writes a brotli (.br) and a gzip (.gz) copy next to every text file of the
// exported site (out/), for the server to hand out to browsers that take
// them (server/src/web-app.ts): a first visit on a slow connection then
// fetches about a quarter of the bytes. Run after the build and after
// sw-manifest.mjs, which lists only the originals.
import { readdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { extname, join } from "node:path";
import { brotliCompressSync, constants, gzipSync } from "node:zlib";

const out = join(import.meta.dirname, "..", process.argv[2] ?? "out");

const TEXT = new Set([
  ".html",
  ".js",
  ".css",
  ".txt",
  ".json",
  ".svg",
  ".webmanifest",
  ".xml",
  ".ico",
]);
// Below this, a compressed copy saves less than a packet.
const MIN_BYTES = 1024;

function walk(path) {
  return readdirSync(path).flatMap((name) => {
    const full = join(path, name);
    return statSync(full).isDirectory() ? walk(full) : [full];
  });
}

let before = 0;
let after = 0;
let count = 0;
for (const file of walk(out)) {
  if (!TEXT.has(extname(file))) continue;
  const data = readFileSync(file);
  if (data.length < MIN_BYTES) continue;
  const br = brotliCompressSync(data, {
    params: {
      [constants.BROTLI_PARAM_QUALITY]: constants.BROTLI_MAX_QUALITY,
      [constants.BROTLI_PARAM_SIZE_HINT]: data.length,
    },
  });
  const gz = gzipSync(data, { level: 9 });
  // Only kept where it is smaller: the server falls back to the original.
  if (br.length < data.length) writeFileSync(`${file}.br`, br);
  if (gz.length < data.length) writeFileSync(`${file}.gz`, gz);
  before += data.length;
  after += Math.min(br.length, data.length);
  count++;
}
const kb = (n) => `${Math.round(n / 1024)} KB`;
console.log(`precompress: ${count} files, ${kb(before)} -> ${kb(after)} (br)`);
