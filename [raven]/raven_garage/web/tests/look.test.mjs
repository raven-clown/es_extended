import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { litOf } from "../src/lib/look.js";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("the letters of a lit button follow the accent of the owner", () => {
  assert.equal(litOf([10, 175, 251]), "rgb(147, 220, 253)");
  assert.equal(litOf([255, 255, 255]), "rgb(255, 255, 255)");
  assert.equal(litOf([0, 0, 0]), "rgb(143, 143, 143)");
});

test("the styles only use what the browser of the game knows", () => {
  const files = readdirSync(src, { recursive: true }).filter((name) => /\.css$/.test(name));
  assert.ok(files.length > 0);
  for (const name of files) {
    readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8")
      .split("\n")
      .forEach((line, i) => assert.doesNotMatch(line, UNKNOWN, `${name}:${i + 1}`));
  }
});
