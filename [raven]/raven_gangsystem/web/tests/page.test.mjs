import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const walk = (dir) => readdirSync(dir).flatMap((name) => (statSync(join(dir, name)).isDirectory() ? walk(join(dir, name)) : [join(dir, name)]));
const files = walk(join(ROOT, "src")).filter((file) => !file.endsWith("mock.js"));
const source = files.map((file) => readFileSync(file, "utf8")).join("\n");
const lua = (path) => readFileSync(join(ROOT, "..", path), "utf8");
const texts = new Set([...lua("config/config.locale.lua").matchAll(/^\s+(\w+) = "/gm)].map((m) => m[1]));

test("every text of the page is in the locale", () => {
  const used = new Set([...source.matchAll(/\bt\.(\w+)/g)].map((m) => m[1]));
  assert.ok(used.size > 80);
  assert.deepEqual([...used].filter((key) => !texts.has(key)), []);
});

test("texts that are put together exist too", () => {
  const need = [];
  for (const id of ["mine", "board", "rank", "story", "council"]) need.push(`page_${id}`);
  for (const id of ["month", "ever"]) need.push(`rank_reset_text_${id}`);
  for (const id of [1, 2, 3, 4]) need.push(`rank_kind_${id}`);
  for (const id of ["members", "cars", "history", "ranks", "gangs", "waits", "rank", "staff", "log"]) need.push(`tab_${id}`);
  for (const id of ["people", "ranks", "gang", "stories", "cars", "goods", "points"]) need.push(`history_${id}`);
  for (const id of ["people", "gang", "cars", "vault", "bank", "goods"]) need.push(`group_${id}`);
  for (const id of ["vault", "shop", "tickets", "welfare"]) need.push(`tab_${id}`);
  for (const id of ["gang", "buyer"]) need.push(`shop_to_${id}`, `shop_to_${id}_text`);
  for (const id of ["ticket_in", "ticket_out"]) need.push(`deed_${id}_why`);
  for (const [, id] of lua("server/welfare.lua").matchAll(/return (?:[^"\n]*(?:and|or) )?"(welfare_\w+|signed_already)"/g)) need.push(id);
  for (const id of ["put", "take", "used", "given"]) need.push(`stored_${id}`);
  for (const [, id] of lua("shared/domain/vault.lua").match(/PARTS = \{(.+)\}/)[1].matchAll(/"(\w+)"/g)) need.push(`day_${id}`);
  for (const id of ["kick", "leave", "lead", "disband"]) need.push(`${id}_title`, `${id}_text`);
  for (const id of ["back", "lock"]) need.push(`car_${id}_title`);
  for (const id of ["lend", "give"]) need.push(`car_${id}`, `car_${id}_text`);
  for (const id of ["left", "disbanded", "expired", "off"]) need.push(`ride_why_${id}`);
  for (const [, id] of lua("shared/domain/cars.lua").match(/LIST <const> = \{(.+)\}/)[1].matchAll(/"(\w+)"/g)) need.push(`ride_${id}`);
  for (const id of ["money", "bank", "black_money"]) need.push(`account_${id}`);
  for (const id of ["gang", "money", "bank", "black_money"]) need.push(`field_from_${id}`);
  for (const id of ["name", "tag", "color", "shape", "logo"]) need.push(`field_${id}`);
  for (const id of ["ask", "yes", "no"]) need.push(`deed_field_${id}`);
  for (const [, id] of lua("shared/domain/logo.lua").matchAll(/nil, "(logo_\w+)"/g)) need.push(id);
  for (const [, id] of readFileSync(join(ROOT, "src/lib/logo.js"), "utf8").matchAll(/"(logo_\w+)"/g)) need.push(id);
  for (const [, id] of lua("server/logos.lua").matchAll(/"((?:logo_|no_)\w+)"/g)) need.push(id);
  for (const id of ["waiting", "running", "paused", "cancelled"]) need.push(`state_${id}`);
  for (const id of ["running", "waiting", "over"]) need.push(`story_none_${id}`, `story_${id}`);
  for (const id of ["won", "lost", "draw", "cancelled"]) need.push(`result_${id}`);
  for (const id of ["start", "score"]) need.push(`banner_${id}`);
  for (const id of ["finish", "cancel"]) need.push(`${id}_title`, `${id}_text`, `story_${id}`);
  for (const id of ["start", "resume", "pause"]) need.push(`story_${id}`);
  for (const id of ["name", "fights", "need", "count", "place", "stake", "from", "till"]) need.push(`story_field_${id}`);
  for (const [, id] of lua("shared/domain/deeds.lua").matchAll(/^ {4}\{ "(\w+)", "/gm)) need.push(`deed_${id}`);
  for (const [, id] of lua("config/config.types.lua").matchAll(/^ {4}\{ group = "\w+", name = "(\w+)"/gm)) need.push(`right_${id}`);
  for (const [, id] of lua("shared/domain/council.lua").match(/RIGHTS = \{([^}]+)\}/)[1].matchAll(/"(\w+)"/g)) need.push(`council_${id}`);
  for (const [, id] of lua("shared/domain/deeds.lua").match(/WHY = \{(.+)\}/)[1].matchAll(/"(\w+)"/g)) need.push(`why_${id}`);
  assert.ok(need.length > 55);
  assert.deepEqual(need.filter((key) => !texts.has(key)), []);
});

test("the browser of the game knows everything the page uses", () => {
  for (const [name, pattern] of Object.entries({ has: /:has\(/, mix: /color-mix\(/, own: /[;{\s](translate|scale|rotate):/, nesting: /^\s+&/m, container: /@container|@layer/, dvh: /\d(dvh|svh|lvh)/ })) {
    const css = files.filter((f) => f.endsWith(".css")).map((f) => readFileSync(f, "utf8")).join("\n") + [...source.matchAll(/<style>([\s\S]*?)<\/style>/g)].map((m) => m[1]).join("\n");
    assert.doesNotMatch(css, pattern, name);
  }
  assert.doesNotMatch(source, /\.(toSorted|toReversed|findLast|structuredClone)\(/);
});

test("a request names a gang by its number", () => {
  const calls = [...source.matchAll(/app\.(?:look|act)\(((?:[^()]|\([^()]*\))*)\)/g)].map((m) => m[1]);
  assert.ok(calls.length > 25);
  assert.deepEqual(calls.filter((args) => /(^|[\s,(])(gang|member|dialog\.gang|office\.gang|app\.own|story|sides)\s*(,|\)|$)/.test(args)), []);
});

test("names of players never become markup", () => {
  assert.doesNotMatch(source, /\{@html|innerHTML|insertAdjacentHTML/);
});
