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

test("every kind of row the bank writes has a text", () => {
  const kinds = [...read("../../../raven_banking/shared/domain/move.lua").match(/Move\.KINDS = \{(.+?)\}/s)[1].matchAll(/"(\w+)"/g)].map((m) => m[1]);
  const texts = read("../../config/config.locale.lua");
  assert.ok(kinds.length > 4);
  for (const kind of kinds) assert.match(texts, new RegExp(`\\bbank_kind_${kind} = "`), kind);
});
