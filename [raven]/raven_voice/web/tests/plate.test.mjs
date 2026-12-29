import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { barsOf, partsOf, placeOf, wordOf, wordsOf } from "../src/lib/plate.js";
import { shape } from "../src/lib/click.js";

const texts = { range_1: "Whisper", range_2: "Normal", range_3: "Shout", custom: "Set", muted: "Muted" };
const plate = { side: "right", edge: "bottom", x: 30, y: 30, scale: 1, range: true, radio: true, call: true, withHud: { x: 30, y: 74 } };
const now = { shown: true, hud: false, range: 2, ranges: 3, radio: 0, call: 0 };

test("the word follows the range, a script and the microphone", () => {
  assert.equal(wordOf(texts, now), "Normal");
  assert.equal(wordOf(texts, { ...now, range: 0 }), "Set");
  assert.equal(wordOf(texts, { ...now, range: 4, rangeName: "Megaphone" }), "Megaphone");
  assert.equal(wordOf(texts, { ...now, muted: true }), "Muted");
  assert.equal(wordOf(texts, { ...now, range: 9 }), "");
});

test("every word keeps its room, once", () => {
  assert.deepEqual(wordsOf(texts, now), ["Whisper", "Normal", "Shout", "Muted"]);
  assert.deepEqual(wordsOf(texts, { ...now, range: 4, ranges: 4, rangeName: "Megaphone" }), ["Whisper", "Normal", "Shout", "Muted", "Megaphone"]);
});

test("three bars whatever the number of ranges", () => {
  assert.deepEqual([1, 2, 3].map((range) => barsOf({ range, ranges: 3 })), [1, 2, 3]);
  assert.deepEqual([1, 5].map((range) => barsOf({ range, ranges: 5 })), [1, 3]);
  assert.equal(barsOf({ range: 2, ranges: 3, muted: true }), 0);
  assert.equal(barsOf({ range: 0, ranges: 3 }), 3);
});

test("next to another HUD only the muted microphone shows", () => {
  assert.deepEqual(partsOf(plate, { ...now, radio: 5, call: 2 }), { range: true, radio: 5, call: true });
  assert.deepEqual(partsOf(plate, { ...now, hud: true, radio: 5 }), { range: false, radio: 0, call: false });
  assert.equal(partsOf(plate, { ...now, hud: true, muted: true }).range, true);
  assert.equal(partsOf({ ...plate, withHud: false }, { ...now, hud: true, muted: true }).range, false);
  assert.equal(partsOf(plate, { ...now, shown: false, muted: true }).range, false);
  assert.equal(partsOf({ ...plate, range: false }, { ...now, muted: true }).range, true);
});

test("the place comes from the config, a mistake falls back", () => {
  assert.match(placeOf(plate, now), /right: calc\(30 \* var\(--p\)\); bottom: calc\(30/);
  assert.match(placeOf(plate, { ...now, hud: true }), /bottom: calc\(74/);
  assert.match(placeOf({ side: "left", edge: "top", x: "a", y: 5 }, now), /left: calc\(30 \* var\(--p\)\); top: calc\(5 .*--plate-scale: 1/);
});

test("the click stays within what can be heard", () => {
  assert.deepEqual(shape({ hz: 1200, ms: 50, noise: 0.5 }), { hz: 1200, seconds: 0.05, noise: 0.5 });
  assert.deepEqual(shape({ hz: 1e9, ms: -5, noise: 7 }), { hz: 8000, seconds: 0.01, noise: 1 });
  assert.deepEqual(shape(), { hz: 1000, seconds: 0.06, noise: 0.5 });
});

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
