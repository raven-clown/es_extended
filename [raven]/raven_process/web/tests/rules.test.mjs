import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { clock, fill, short, span } from "../src/lib/format.js";
import { bagLine, cards, emptyNote, furnace, got, left, promise, sweep, tip, total } from "../src/lib/rules.js";

const texts = { hours: "%s h %s min", minutes: "%s min", seconds: "%s s", hud_stop: "stop", hud_stop_batch: "stop batch", hud_again: "again", hud_next: "%s %s then %s", hud_last: "last %s %s", furnace_free_note: "%s, %s", furnace_needs: "need %s", furnace_bag: "bag %s" };
const keys = { use: "E", stop: "X" };
const work = (over) => ({
  way: "steady", takes: [{ label: "Rice", count: 2 }], gives: [{ label: "Flour", count: 1 }], held: [20], made: [3], rounds: 10, done: 3, can: 10, running: true, keys, stations: [], station: 1, stars: [], ...over,
});

test("numbers stay short enough for a card", () => {
  assert.deepEqual([0, 9999, 15238, 123456, 2500000, -4, "x"].map(short), ["0", "9999", "15.2k", "123k", "2.5m", "0", "0"]);
  for (const n of [9999, 99999, 999999, 9999999, 999999999]) assert.ok(short(n).length <= 5, String(n));
});

test("times read as a clock and as words", () => {
  assert.deepEqual([57000, 725000, 3729000, 1, -5].map(clock), ["0:57", "12:05", "1:02:09", "0:01", "0:00"]);
  assert.deepEqual([3000, 2500, 59000, 61000, 4320000].map((ms) => span(ms, texts)), ["3 s", "2.5 s", "59 s", "1 min", "1 h 12 min"]);
  assert.equal(fill("%s of %s", 1), "1 of ");
});

test("what does not fit on a side is counted on the last card", () => {
  const five = [1, 2, 3, 4, 5].map((n) => ({ label: `Thing ${n}` }));
  assert.deepEqual(cards(five, [1, 2, 3, 4, 5], "+").map((card) => [card.label, card.text]), [["Thing 1", "+1"], ["Thing 2", "+2"], ["Thing 3", "+3"], ["+2", ""]]);
  assert.equal(cards(five.slice(0, 4), []).length, 4);
});

test("a batch counts what is used and what is sure to come out", () => {
  assert.deepEqual(left(work()), [20]);
  assert.deepEqual(left(work({ way: "batch" })), [14]);
  assert.deepEqual(left(work({ way: "batch", over: true })), [20]);
  assert.deepEqual(got(work({ way: "batch", gives: [{ count: 2 }, { count: 1, open: true }], made: [] })), [6, null]);
  assert.deepEqual(got(work({ way: "batch", over: true, made: [7] })), [7]);
  assert.equal(cards([{ label: "a" }], [null], "+")[0].text, "");
});

test("the ring goes to the end of this round, by hand it is one round", () => {
  assert.deepEqual(sweep(work()), [0.3, 0.4]);
  assert.deepEqual(sweep(work({ running: false })), [0.3, 0.3]);
  assert.deepEqual(sweep(work({ way: "hand" })), [0, 1]);
  assert.equal(total(work({ way: "hand", can: 4 })), 7);
  assert.equal(total(work({ way: "hand", can: 0 })), 4);
  assert.equal(total(work()), 10);
});

test("the line below says what the keys do now", () => {
  assert.deepEqual(tip(work(), texts, true), { key: "X", text: "stop" });
  assert.equal(tip(work(), texts, false), null);
  assert.equal(tip(work({ way: "batch" }), texts, true).text, "stop batch");
  assert.deepEqual(tip(work({ way: "hand", over: true }), texts, true), { key: "E", text: "again" });
  assert.equal(tip(work({ way: "hand", over: true, can: 0 }), texts, true), null);
  assert.equal(tip(work({ over: true }), texts, true), null);
  const stations = [{ label: "Wash" }, { label: "Smelt" }, { label: "Cast" }];
  assert.equal(tip(work({ way: "chain", stations, waiting: true, running: false }), texts, false).text, "Smelt 10 then Cast");
  assert.equal(tip(work({ way: "chain", stations, waiting: true, station: 2 }), texts, true).text, "last Cast 10");
});

test("a chain promises what it can and shows the real number at the end", () => {
  assert.equal(promise(work({ rounds: 5 }), 0), "x5");
  assert.equal(promise(work({ rounds: 5, gives: [{ count: 1, open: true }] }), 0), "x5+");
  assert.equal(promise(work({ rounds: 5, over: true, made: [6] }), 0), "x6");
});

test("a furnace follows from when it was filled", () => {
  const recipes = [{ takes: [{ count: 2, label: "Iron" }], gives: [{ count: 1, label: "Steel" }, { count: 1, label: "Slag", open: true }] }];
  const half = furnace([1, 1, 10, 2, 1000, 0], 5500, recipes);
  assert.deepEqual([half.done, half.out, half.over, half.part, half.wait, half.takes[0].text, half.gives[0].text, half.gives[1].text], [5, 3, false, 0.55, 4500, "10", "3", "3+"]);
  const over = furnace([1, 1, 10, 0, 1000, 0], 70000, recipes);
  assert.deepEqual([over.done, over.over, over.ago, over.takes[0].text], [10, true, 60000, ""]);
  const gone = furnace([1, 0, 10, 0, 1000, 0], 5000, recipes);
  assert.deepEqual([gone.gone, gone.over, gone.takes], [true, true, []]);
  assert.equal(furnace([1, 1, 10, 0, 1000, 0], -50, recipes).done, 0);
});

test("an empty furnace says how much fits or what is missing", () => {
  const recipe = { duration: 3000, takes: [{ label: "Iron", count: 2 }, { label: "Sand", count: 1 }], gives: [{ label: "Steel", count: 1 }], fuel: { label: "Coal", count: 1 } };
  assert.equal(emptyNote(recipe, { can: 9, takes: [20, 9], gives: [0], fuel: 4 }, texts), "9, 3 s");
  assert.equal(emptyNote(recipe, { can: 0, takes: [1, 5], gives: [0], fuel: 0 }, texts), "need 2 Iron, 1 Coal");
  assert.equal(bagLine(recipe, { can: 0, takes: [1, 5], gives: [3], fuel: 0 }, texts), "bag 1 Iron, 5 Sand, 0 Coal, 3 Steel");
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

test("every text and icon the page asks for is there", () => {
  const locale = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
  const icons = readFileSync(new URL("components/Icon.svelte", src), "utf8");
  const book = readFileSync(new URL("../../shared/domain/book.lua", import.meta.url), "utf8");
  const files = readdirSync(src, { recursive: true }).filter((name) => /\.(js|svelte)$/.test(name) && !name.endsWith("mock.js"));
  for (const name of files) {
    const text = readFileSync(new URL(name.replaceAll("\\", "/"), src), "utf8");
    for (const [, key] of text.matchAll(/texts\.(\w+)/g)) assert.match(locale, new RegExp(`\\n\\s+${key} = "`), key);
  }
  for (const [, icon] of book.match(/ICONS = \{([^}]+)\}/)[1].matchAll(/"(\w+)"/g)) assert.ok(icons.includes(`\n    ${icon}: "`), icon);
});
