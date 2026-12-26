import { readdirSync, readFileSync } from "node:fs";
import { test } from "node:test";
import assert from "node:assert/strict";

const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);
const files = readdirSync(src, { recursive: true }).filter((name) => /\.(css|svelte)$/.test(name));

test("no style uses what the browser of the game does not know", () => {
  const found = [];
  for (const name of files) {
    const text = readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8");
    for (const [i, line] of text.split("\n").entries()) {
      if (UNKNOWN.test(line)) found.push(`${name}:${i + 1} ${line.trim()}`);
    }
  }
  assert.ok(files.length > 5);
  assert.deepEqual(found, []);
});
