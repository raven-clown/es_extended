import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const read = (path) => readFileSync(new URL(path, import.meta.url), "utf8");

test("what the page follows live gets through the game", () => {
  const game = read("../../client/main.lua").match(/local LIVE <const> = \{(.+?)\}/s)[1];
  const page = read("../src/App.svelte").match(/live\(m\) \{\s+const run = \{(.+?)\}\[m\.what\]/s)[1];
  const names = [...page.matchAll(/(\w+):/g)].map((m) => m[1]);
  assert.ok(names.length > 4);
  for (const name of names) assert.match(game, new RegExp(`\\b${name} = true`), name);
});
