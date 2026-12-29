import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);
const files = readdirSync(src, { recursive: true }).map((name) => name.replaceAll("\\", "/"));
const read = (name) => readFileSync(new URL(name, src), "utf8");

test("the styles only use what the browser of the game knows", () => {
  const styled = files.filter((name) => /\.(css|svelte)$/.test(name));
  assert.ok(styled.length > 0);
  for (const name of styled) {
    read(name).split("\n").forEach((line, i) => assert.doesNotMatch(line, UNKNOWN, `${name}:${i + 1}`));
  }
});

test("every text the page asks for is in the locale, and nothing is there for nobody", () => {
  const locale = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
  const start = locale.indexOf("ui = {");
  const known = new Set([...locale.slice(start, locale.indexOf("\n    },", start)).matchAll(/^\s{8}(\w+)\s*=\s*"/gm)].map(([, key]) => key));
  const source = files.filter((name) => /\.(svelte|js)$/.test(name) && !name.endsWith("mock.js")).map(read).join("\n");
  const client = readdirSync(new URL("../../client/", import.meta.url)).map((name) => readFileSync(new URL(`../../client/${name}`, import.meta.url), "utf8")).join("\n");
  const asked = new Set([...source.matchAll(/\bL\.(\w+)/g)].map(([, key]) => key));
  for (const key of asked) assert.ok(known.has(key), `${key} is missing`);
  // Names that are put together, such as how_ and a number
  const built = /^(how_|locker_|award_|mode_|wish_|rank_|period_|sort_|lens_|avg_)/;
  for (const key of known) assert.ok(asked.has(key) || built.test(key) || new RegExp(`\\b${key}\\b`).test(source + client), `${key} is used by nobody`);
});

test("text from players is never read as a page", () => {
  for (const name of files.filter((file) => /\.(svelte|js)$/.test(file) && !file.endsWith("mock.js"))) assert.doesNotMatch(read(name), /\{@html|innerHTML|insertAdjacentHTML/, name);
});

test("the ring of the focus stays inside the lists, they cut off what is outside", () => {
  const rule = read("styles/window.css").match(/\.scroll button:focus-visible,\s*\.tables button:focus-visible,\s*\.list button:focus-visible \{([^}]*)\}/);
  assert.match(rule?.[1] || "", /outline-offset: calc\(-/);
});

test("white stays readable on the rounds of a light gang", () => {
  const alpha = Number(read("components/window/Detail.svelte").match(/\.rounds span \{[^}]*background: rgba\(var\(--tone\), ([\d.]+)\)/)[1]);
  assert.ok(alpha <= 0.5);
});
