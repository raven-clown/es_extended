import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("the styles only use what the browser of the game knows", () => {
  const files = readdirSync(src, { recursive: true }).filter((name) => /\.(css|svelte)$/.test(name));
  assert.ok(files.length > 0);
  for (const name of files) {
    readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8")
      .split("\n")
      .forEach((line, i) => assert.doesNotMatch(line, UNKNOWN, `${name}:${i + 1}`));
  }
});

test("the tinted parts of the card take the colors of the config", () => {
  const css = readFileSync(new URL("styles/games.css", src), "utf8");
  for (const [rule, name] of [[/\.cap\.good \{([^}]*)\}/, "--ok-rgb"], [/\.cap\.bad \{([^}]*)\}/, "--red-rgb"], [/\.torch\.hot \{([^}]*)\}/, "--warn-rgb"]]) {
    const parts = css.match(rule)[1].match(/box-shadow:[^;]*|background:[^;]*/g).join();
    assert.ok(parts.includes(`rgba(var(${name}), `), name);
    assert.doesNotMatch(parts, /rgba\(\d/);
  }
});

test("the tile under the hand stays in its place on the board of the card", () => {
  const rule = readFileSync(new URL("styles/games.css", src), "utf8").match(/\.bit\.at \{([^}]*)\}/)[1];
  assert.match(rule, /position: static/);
});
