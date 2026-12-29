import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { litOf } from "../src/lib/look.js";
import { mockLocale } from "../src/lib/mock.js";
import { scrollFor } from "../src/lib/tabs.js";
import { badgeOf } from "../src/lib/vehicles.js";

// The game's browser drops a whole declaration or rule when it does not know one of these
const UNKNOWN = /color-mix\(|:has\(|(?<![\w.-])(?:translate|rotate|scale)\s*:\s/;
const src = new URL("../src/", import.meta.url);

test("the letters of a lit button follow the accent of the owner", () => {
  assert.equal(litOf([10, 175, 251]), "rgb(147, 220, 253)");
  assert.equal(litOf([255, 255, 255]), "rgb(255, 255, 255)");
  assert.equal(litOf([0, 0, 0]), "rgb(143, 143, 143)");
});

test("the chosen tab is always in sight", () => {
  assert.equal(scrollFor(0, 80, 1250, 400), 0);
  assert.equal(scrollFor(900, 100, 0, 400), 640);
  assert.equal(scrollFor(200, 100, 100, 400), 100);
});

test("the time that is left has its own text, and an older locale keeps the one from before", () => {
  const car = { role: "owner", expires: 7200 };
  assert.match(badgeOf(car, { ...mockLocale, time_left: "noch %s" }, 0, 1).sub, /, noch 2h 0m$/);
  assert.match(badgeOf(car, { ...mockLocale, time_left: undefined }, 0, 1).sub, /, 2h 0m left$/);
});

test("the text color of the config reaches every name and number", () => {
  const css = readFileSync(new URL("styles/garage.css", src), "utf8");
  assert.doesNotMatch(css, /[^-]color: #fff/);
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
