import { test } from "node:test";
import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";

const src = new URL("../src/", import.meta.url);
const files = readdirSync(src, { recursive: true }).filter((name) => /\.(svelte|js)$/.test(name) && !name.includes("mock"));
const code = files.map((name) => readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8")).join("\n");
const locale = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
const ui = locale.slice(locale.indexOf("ui = {"));
const known = new Set([...ui.matchAll(/(\w+) = ["{]/g)].map((found) => found[1]));

test("every text the page asks for is in the locale", () => {
  const asked = new Set([...code.matchAll(/\b(?:t|say|word)\(\s*"(\w+)"/g)].map((found) => found[1]));
  assert.ok(asked.size > 60);
  assert.deepEqual([...asked].filter((key) => !known.has(key)), []);
});

test("every line of the locale is used by somebody", () => {
  const lua = readdirSync(new URL("../../client/", import.meta.url)).map((name) => readFileSync(new URL(`../../client/${name}`, import.meta.url), "utf8")).join("\n");
  const own = [...ui.matchAll(/^ {8}(\w+) = "/gm)].map((found) => found[1]);
  const shops = ["clothes", "barber", "masks", "hats", "glasses", "jewellery", "surgery", "creation", "staff"];
  assert.deepEqual(own.filter((key) => !shops.includes(key) && !new RegExp(`"${key}"|\\b${key}\\b`).test(code + lua) && !/^add_/.test(key)), []);
});
