// upstream/ holds single files of abap2UI5 (TOOLING in build.mjs). A file that
// starts to import another one breaks every standard delivery until the list
// names it too - this says which one is missing.
import test from "node:test";
import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const upstream = join(dirname(fileURLToPath(import.meta.url)), "..", "upstream");
const RELATIVE = /(?:\bfrom\s*|\bimport\s*\(?\s*|\brequire\s*\(\s*|\)\s*\(\s*)["'](\.\.?\/[^"']+)["']/g;

test("every file the abap2UI5 tooling imports is in upstream/", () => {
  const scripts = readdirSync(upstream, { recursive: true }).filter((f) => /\.(mjs|js)$/.test(f));
  assert.ok(scripts.includes(join("tools", "bsp_rename", "rename-bsp.mjs")));
  const missing = [];
  for (const file of scripts) {
    const from = dirname(join(upstream, file));
    for (const [, spec] of readFileSync(join(upstream, file), "utf8").matchAll(RELATIVE)) {
      const target = join(from, spec);
      if (!existsSync(target)) missing.push(`${relative(upstream, target)} (imported by ${file})`);
    }
  }
  assert.deepEqual(missing, [], "add them to TOOLING in build.mjs");
});
