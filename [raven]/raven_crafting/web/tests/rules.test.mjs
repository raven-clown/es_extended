import { test } from "node:test";
import assert from "node:assert/strict";
import {
  bestOf,
  boostRoom,
  carriedOf,
  chanceOf,
  guaranteeOf,
  haveOf,
  limitOf,
  matches,
  openTo,
  recipePictures,
  setCounter,
  shortOf,
  statusOf,
  timesOf,
  vaultsOf,
} from "../src/lib/rules.js";
import { amount, duration, fill, percent, short, span } from "../src/lib/format.js";

const item = (name, count = 1, more = {}) => ({ id: `item:${name}`, kind: "item", name, count, ...more });
const weapon = (name, more = {}) => ({ id: `weapon:${name}`, kind: "weapon", name, count: 1, ...more });
const method = (more = {}) => ({ index: 1, most: 10, chance: 100, gives: [item("kit")], uses: [item("iron", 5)], needs: [], boost: [], protect: [], vaults: [], ...more });
const recipe = (...methods) => ({ index: 1, name: "kit", methods: methods.map((m, i) => ({ ...m, index: i + 1 })) });
const ctx = (held, more = {}) => ({ held, state: { counters: [], vaults: [], denied: [], ...more.state }, vault: more.vault ?? 0, passed: more.passed ?? 0 });

test("the player and the picked vault count together, a weapon only on the player", () => {
  const vault = { held: { "item:iron": 7, "weapon:BAT": 1 } };
  assert.equal(haveOf(item("iron"), { "item:iron": 2 }, vault), 9);
  assert.equal(haveOf(weapon("BAT"), {}, vault), 0);
  assert.equal(haveOf(item("iron"), [], null), 0);
});

test("how many in a row the ingredients are enough for", () => {
  assert.equal(timesOf(method(), { "item:iron": 14 }, null), 2);
  assert.equal(timesOf(method(), { "item:iron": 4 }, { held: { "item:iron": 11 } }), 3);
  assert.equal(timesOf(method({ needs: [item("hammer")] }), { "item:iron": 50 }, null), 0);
  assert.equal(timesOf(method({ needs: [item("hammer")] }), { "item:iron": 50, "item:hammer": 1 }, null), 10);
  assert.equal(timesOf(method({ needs: [item("blank", 1, { onSuccess: [] })] }), { "item:iron": 50, "item:blank": 3 }, null), 3);
  assert.equal(timesOf(method({ gives: [weapon("BAT")] }), { "item:iron": 50 }, null), 1);
});

test("a booster of the same item as an ingredient comes from the player alone", () => {
  const m = method({ chance: 50, boost: [item("iron", 1, { chance: 10, most: 5 })] });
  assert.equal(timesOf(m, { "item:iron": 2 }, { held: { "item:iron": 30 } }, { boost: { 1: 1 } }), 2);
  assert.equal(timesOf(m, { "item:iron": 12 }, null, { boost: { 1: 1 } }), 2);
});

test("what is short names each thing once", () => {
  const m = method({ needs: [item("hammer")], boost: [item("torch", 2, { chance: 10, most: 3 })], protect: [item("wax")] });
  assert.deepEqual(shortOf(m, {}, null), ["item:iron", "item:hammer"]);
  assert.deepEqual(shortOf(m, { "item:iron": 5, "item:hammer": 1, "item:torch": 3 }, null, { boost: { 1: 2 }, protect: 1 }), ["item:torch", "item:wax"]);
});

test("boosters raise the chance up to 100 and leave room for each other", () => {
  const m = method({ chance: 60, boost: [item("a", 1, { chance: 15, most: 3 }), item("b", 1, { chance: 10, most: 4 })] });
  assert.equal(chanceOf(m, { 1: 2 }, false), 90);
  assert.equal(chanceOf(m, { 1: 3, 2: 4 }, false), 100);
  assert.equal(chanceOf(m, {}, true), 100);
  assert.equal(chanceOf(method({ chance: undefined }), {}, false), null);
  assert.equal(boostRoom(m, 1, { boost: { 1: 2 } }), 1);
  assert.equal(boostRoom(m, 0, { boost: {} }), 3);
});

test("a guarantee and a limit read their counters", () => {
  const m = method({ guarantee: { counter: 1, after: 4 }, limit: { counter: 2, count: 3, seconds: 60 } });
  const state = { counters: [{ counter: 1, points: 3 }, { counter: 2, points: 3, left: 40 }] };
  assert.deepEqual(guaranteeOf(state, m), { points: 3, after: 4, left: 1, due: false });
  assert.deepEqual(limitOf(state, m, 10), { count: 3, used: 3, left: 0, wait: 30 });
  assert.equal(limitOf(state, m, 40).left, 3);
  setCounter(state, 1, 4);
  setCounter(state, 9, 1);
  assert.equal(guaranteeOf(state, m).due, true);
  assert.equal(state.counters.length, 3);
});

test("the state of a recipe is the best of its methods", () => {
  const cheap = method({ uses: [item("iron", 5)] });
  const dear = method({ uses: [item("iron", 5), item("gold")] });
  const r = recipe(dear, cheap);
  assert.deepEqual(bestOf(r, ctx({ "item:iron": 11 })), { kind: "ready", times: 2, method: 2 });
  assert.deepEqual(bestOf(r, ctx({})), { kind: "missing", times: 0, missing: 2, method: 1 });
  const denied = [{ recipe: 1, method: 0, why: "unavailable" }];
  assert.equal(bestOf(r, ctx({ "item:iron": 50 }, { state: { denied } })).kind, "off");
  assert.equal(openTo(r, { denied }), false);
  assert.equal(openTo(r, { denied: [{ recipe: 1, method: 1, why: "no_access" }] }), true);
});

test("a vault only counts where the method takes it", () => {
  const vaults = [{ place: 1, index: 4, held: { "item:iron": 50 } }];
  const with4 = method({ vaults: [4], most: 6 });
  assert.equal(statusOf(recipe(with4), with4, ctx({}, { vault: 1, state: { vaults } })).times, 6);
  assert.equal(statusOf(recipe(method()), method(), ctx({}, { vault: 1, state: { vaults } })).kind, "missing");
  assert.equal(statusOf(recipe(with4), with4, ctx({}, { state: { vaults } })).kind, "missing");
  assert.equal(vaultsOf({ vaults }, with4).length, 1);
});

test("a weapon the player carries can not be made again, unless it is used up", () => {
  const held = { "weapon:BAT": 1 };
  assert.equal(carriedOf(method({ gives: [weapon("BAT")] }), held), true);
  assert.equal(carriedOf(method({ gives: [weapon("BAT")], uses: [weapon("BAT")] }), held), false);
  assert.equal(carriedOf(method({ gives: [item("kit"), weapon("BAT", { chance: 5 })] }), held), false);
});

test("the search looks at names, labels and ingredients", () => {
  const r = recipe(method());
  const names = { "item:kit": "Repair kit", "item:iron": "Iron bar" };
  assert.deepEqual(["repair", "BAR", "iron", "kit", "", "wood"].map((q) => matches(r, names, q)), [true, true, true, true, true, false]);
});

test("a picture of your own comes first", () => {
  const r = recipe(method({ gives: [weapon("WEAPON_BAT")] }));
  assert.deepEqual(recipePictures(r, "x"), ["x/WEAPON_BAT.png", "x/weapon_bat.png"]);
  assert.equal(recipePictures({ ...r, image: "bat.webp" }, "x")[0], "x/bat.webp");
  assert.equal(recipePictures({ ...r, image: "nui://a/b.png" }, "x")[0], "nui://a/b.png");
});

test("numbers and times are short", () => {
  assert.deepEqual([999, 12345, 150000, 1250000, 3e9].map(short), ["999", "12,345", "150K", "1.2M", "3B"]);
  assert.equal(amount({ kind: "account" }, 750), "$750");
  assert.deepEqual([2500, 6000, 65000].map(duration), ["2.5s", "6s", "1m 5s"]);
  assert.deepEqual([0, 59.2, 3700, 90000].map(span), ["0s", "1m 0s", "1h 1m", "1d 1h"]);
  assert.equal(fill("+%s% each", percent(12.5)), "+12.5% each");
});
