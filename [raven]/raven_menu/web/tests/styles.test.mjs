import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("the styles only use what the browser of the game knows", () => {
  const files = readdirSync(src).filter((name) => name.endsWith(".css"));
  assert.ok(files.length > 0);
  for (const name of files) {
    readFileSync(new URL(name, src), "utf8")
      .split("\n")
      .forEach((line, i) => assert.doesNotMatch(line, UNKNOWN, `${name}:${i + 1}`));
  }
});

const css = readFileSync(new URL("menu.css", src), "utf8");
const heightOf = (name) => Number(css.match(new RegExp(`\n\\.${name} \\{[^}]*?height: calc\\((\\d+) \\* var\\(--u\\)\\)`))[1]);
const number = (file, name) => Number(readFileSync(new URL(file, src), "utf8").match(new RegExp(`const ${name} = (\\d+);`))[1]);

test("the script counts with the heights of the styles", () => {
  assert.equal(number("rows.js", "HEAD"), heightOf("mh"));
  assert.equal(number("table.js", "COLUMNS"), heightOf("th"));
  assert.equal(number("rows.js", "ROW"), Number(css.match(/--row: calc\((\d+) \* var\(--u\)\)/)[1]));
});

// An opacity on the list alone would lift its strips over the lit row
test("a jump fades the lit row together with the list", () => {
  assert.match(readFileSync(new URL("rows.js", src), "utf8"), /slide\.animate\(/);
  assert.doesNotMatch(readFileSync(new URL("rows.js", src), "utf8"), /list\.animate\(/);
});
