import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { applyLook } from "../src/lib/look.js";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

function page() {
  const set = {};
  const known = { "#ffb340": "rgb(255, 179, 64)", "#3ecf8e": "rgb(62, 207, 142)" };
  globalThis.document = {
    documentElement: { style: { setProperty: (name, value) => (set[name] = value) } },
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

test("warning and danger reach what is made from them", () => {
  const set = page();
  applyLook({ colors: { warning: "#ffb340", danger: "#3ecf8e" } });
  assert.equal(set["--warn"], "#ffb340");
  assert.equal(set["--warn-rgb"], "255, 179, 64");
  assert.equal(set["--red-rgb"], "62, 207, 142");
  assert.equal("--lit" in set, false);
});

test("a window color of the config reaches the shortcuts on the screen", () => {
  const set = page();
  applyLook({ colors: { window: "#3ecf8e" } });
  assert.equal(set["--frame"], "#3ecf8e");
  assert.equal(set["--hud"], "#3ecf8e");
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
