import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("rows make room in a way the browser of the game can animate", () => {
  const motion = readFileSync(new URL("styles/motion.css", src), "utf8");
  assert.doesNotMatch(motion, /transition:[^;]*grid-template/);
});

test("the preview in the form has one height, so the form never grows while typing", () => {
  const stand = readFileSync(new URL("styles/designs/base.css", src), "utf8").match(/\n\.stand \{([^}]*)\}/)[1];
  assert.match(stand, /(?<![\w-])height: calc/);
  assert.doesNotMatch(stand, /min-height/);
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
