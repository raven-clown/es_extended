import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { clock, distance, fill } from "../src/lib/format.js";
import { along, big, cards, ring, side } from "../src/lib/view.js";

const source = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
const locale = Object.fromEntries([...source.slice(source.indexOf("Config.Locale.ui")).matchAll(/^\s*(\w+)\s*=\s*"(.*)",/gm)].map(([, key, text]) => [key, text]));
const config = { locale, currency: "$", giveup: 3000 };

const down = (more) => ({
  style: "line", left: 180, since: 0, called: false, medics: true, members: 3, call: 0, ring: 0, giveup: 180, move: true, canCall: true, moveIn: 0, ...more,
});
const action = (kind, key, more) => ({ kind, key, wait: 0, hold: 0, on: true, fee: 0, ...more });
const event = (mode, more) => down({ style: "ring", left: false, members: 0, move: false, giveup: false, mode: { label: "Airdrop", style: "ring", actions: [], ...mode }, ...more });
const keys = (list) => list.map((card) => card.key).join(" ");

test("times, distances and texts are written the way people read them", () => {
  assert.deepEqual([clock(0), clock(9), clock(1906), clock(3601), clock(-4)], ["0:00", "0:09", "31:46", "1:00:01", "0:00"]);
  assert.deepEqual(distance(640, locale), ["", "640", " m"]);
  assert.deepEqual(distance(1840, locale), ["", "1.8", " km"]);
  assert.deepEqual(distance(12400, locale), ["", "12", " km"]);
  assert.deepEqual(distance(640, { meters: "in {n} meters" }), ["in ", "640", " meters"]);
  assert.equal(fill("{n} of {all} {what}", { n: 1, all: 3 }), "1 of 3 {what}");
});

test("a button that can do nothing is not there", () => {
  assert.equal(keys(cards(down(), 0, config)), "call gang move leave");
  assert.equal(keys(cards(down({ medics: false, members: 0, giveup: false }), 0, config)), "move");
  assert.equal(keys(cards(down({ canCall: false, move: false }), 0, config)), "gang leave");
  assert.equal(keys(cards(event({ actions: [action("respawn", "respawn"), action("help", "call", { on: false })] }), 0, config)), "respawn");
  assert.equal(keys(cards(event({ lives: 0, actions: [action("respawn", "respawn"), action("leave", "leave")] }), 0, config)), "leave");
});

test("a button that has to wait counts down and opens at the end", () => {
  const give = (gone) => cards(down(), gone, config).at(-1);
  assert.deepEqual([give(0).wait, give(0).note], [180, "Possible in 3:00"]);
  assert.deepEqual([give(179.2).wait, give(179.2).note], [1, "Possible in 0:01"]);
  assert.deepEqual([give(180).wait, give(180).note], [0, "Hold, the hospital takes $3,000"]);
  assert.equal(cards(down({ giveup: 0 }), 0, { ...config, giveup: 0 }).at(-1).note, locale.giveup_free);
});

test("a second call has another title", () => {
  assert.deepEqual(cards(down({ called: true, call: 60 }), 10, config)[0], { key: "call", wait: 50, title: locale.call_again, note: "Possible in 0:50" });
});

test("the buttons of an event say what its script gave, and something useful without it", () => {
  const actions = [
    action("respawn", "respawn", { wait: 10, note: "At the harbour" }), action("help", "call"), action("custom", "vote", { label: "Vote", count: [1, 3] }), action("leave", "leave", { hold: 3, fee: 500 }),
  ];
  const list = cards(event({ actions }), 0, config, { meters: 26 });
  assert.deepEqual(list.map((card) => card.note), ["At the harbour", "The nearest is 26 m away", "1 of 3", "Hold, costs $500"]);
  assert.deepEqual(list.map((card) => card.title), [locale.respawn, locale.help, "Vote", locale.leave]);
  assert.deepEqual([list[0].wait, list[0].main, list[3].danger], [10, true, true]);
  assert.equal(cards(event({ style: "battle", actions }), 0, config)[0].note, "Possible in 0:10");
});

test("an event that lets medics in has their button, unless one of its own is on that key", () => {
  assert.equal(keys(cards(event({ call: true, actions: [action("help", "vote")] }), 0, config)), "vote call");
  assert.equal(cards(event({ call: true, actions: [action("help", "call")] }), 0, config).length, 1);
  assert.equal(cards(event({ call: false, actions: [action("help", "vote")] }), 0, config).length, 1);
});

test("the ring counts to the respawn, and shows the time without one", () => {
  const actions = [action("respawn", "respawn", { wait: 10 })];
  assert.deepEqual(ring(event({ actions }, { since: 4 }), 0), { kind: "until_back", seconds: 6, part: 0.6 });
  assert.equal(ring(event({ actions }, { since: 4 }), 6).kind, "ready");
  assert.deepEqual(ring(event({ actions, lives: 0 }, { since: 4 }), 2), { kind: "waiting", seconds: 6, part: 0 });
  assert.deepEqual(ring(event({}, { since: 60, left: 60 }), 30), { kind: "until_up", seconds: 30, part: 0.25 });
});

test("the big time never goes below zero and counts up when nothing ends it", () => {
  assert.deepEqual(big(down(), 500), { down: true, seconds: 0 });
  assert.deepEqual(big(down({ left: false, since: 40 }), 2.4), { down: false, seconds: 42 });
});

test("the right side says what is known about help", () => {
  assert.equal(side(down(), false, locale), locale.call_first);
  assert.equal(side(down({ medics: false }), false, locale), locale.no_medics);
  assert.equal(side(down({ called: true }), false, locale), locale.called);
  assert.equal(side(down({ called: true }), 0, locale), null);
  assert.deepEqual([along(0, 1500), along(750, 1500), along(9000, 1500)], [0, 0.5, 1]);
});

test("every text the page asks for is in the config", () => {
  const files = ["lib/view.js", "components/Line.svelte", "components/Ring.svelte", "components/Battle.svelte", "lib/format.js"];
  for (const file of files) {
    const code = readFileSync(new URL(`../src/${file}`, import.meta.url), "utf8");
    for (const [, key] of code.matchAll(/\b(?:L|locale)\.(\w+)/g)) assert.ok(key in locale, `${file}: ${key}`);
  }
  for (const kind of ["respawn", "help", "leave", "custom", "until_up", "until_back", "waiting", "ready"]) assert.ok(kind in locale, kind);
});
