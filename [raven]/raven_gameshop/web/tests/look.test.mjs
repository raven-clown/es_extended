import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { accentOf, applyLook } from "../src/lib/look.js";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

function page() {
  const set = {};
  const known = { "#ffb340": "rgb(255, 179, 64)", "#3ecf8e": "rgb(62, 207, 142)" };
  globalThis.document = {
    documentElement: { style: { setProperty: (name, value) => (set[name] = value), removeProperty: (name) => delete set[name] } },
    createElement: () => ({ style: {}, remove() {} }),
    body: { appendChild() {} },
  };
  globalThis.getComputedStyle = (node) => ({ color: known[node.style.color] });
  globalThis.CSS = { supports: (_, value) => value in known };
  return set;
}

test("a color of the config reaches the glow and the light letters", () => {
  const set = page();
  applyLook({ colors: { accent: "#ffb340", success: "#3ecf8e", danger: "no color" } });
  assert.equal(set["--accent"], "#ffb340");
  assert.equal(set["--accent-rgb"], "255, 179, 64");
  assert.equal(set["--lit"], "rgb(255, 222, 171)");
  assert.equal(set["--ok-rgb"], "62, 207, 142");
  assert.equal("--red" in set, false);
});

test("a card in a color of its own takes the glow and the letters with it", () => {
  page();
  assert.equal(accentOf("#ffb340"), "--accent:#ffb340;--accent-rgb:255, 179, 64;--lit:rgb(255, 222, 171)");
  assert.equal(accentOf("no color"), "");
  assert.equal(accentOf(undefined), "");
});

test("warning and danger reach what is made from them", () => {
  const set = page();
  applyLook({ colors: { warning: "#ffb340", danger: "#3ecf8e" } });
  assert.equal(set["--warn"], "#ffb340");
  assert.equal(set["--warn-rgb"], "255, 179, 64");
  assert.equal(set["--red-rgb"], "62, 207, 142");
  assert.equal("--lit" in set, false);
});

test("a panel color of the config reaches the plates of the machines", () => {
  const set = page();
  applyLook({ colors: { panel: "#3ecf8e" } });
  assert.equal(set["--glass-panel"], "#3ecf8e");
  assert.equal(set["--plate"], "#3ecf8e");
});

test("a theme that only sets the accent does not keep the light of the usual one", () => {
  const css = readFileSync(new URL("styles/gameshop.css", src), "utf8");
  assert.match(css, /\.world > \* \{[^}]*--wash: rgba\(var\(--accent-rgb\)/);
  assert.match(css, /\[class\*="theme-"\] \{\s*--lit:/);
});

test("the styles only use what the browser of the game knows", () => {
  const files = readdirSync(src, { recursive: true }).filter((name) => /\.(css|svelte)$/.test(name));
  assert.ok(files.length > 0);
  for (const name of files) {
    readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8")
      .split("\n")
      .forEach((line, i) => assert.doesNotMatch(line, UNKNOWN, `${name}:${i + 1}`));
  }
});
