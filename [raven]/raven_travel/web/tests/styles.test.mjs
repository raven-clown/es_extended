import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { litFor } from "../src/lib/follow.js";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("the light letters follow the accent of custom.css", () => {
  assert.equal(litFor(" 255, 179, 64", " #8fdcff"), "rgb(255, 222, 171)");
  assert.equal(litFor("10, 175, 251", "#8fdcff"), null);
  assert.equal(litFor("255, 179, 64", "#ffffff"), null);
  assert.equal(litFor("", "#8fdcff"), null);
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
