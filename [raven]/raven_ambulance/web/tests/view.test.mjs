import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { test } from "node:test";
import { clock, distance, fill } from "../src/lib/format.js";
import { along, big, buttons, lives, ring, side } from "../src/lib/view.js";

const source = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
const locale = Object.fromEntries([...source.slice(source.indexOf("Config.Locale.ui")).matchAll(/^\s*(\w+)\s*=\s*"(.*)",/gm)].map(([, key, text]) => [key, text]));
const config = { locale, currency: "$", giveup: 3000 };

const down = (more) => ({
  style: "line", left: 180, since: 0, called: false, medics: 3, members: 3, call: 0, ring: 0, giveup: 180, move: true, canCall: true, moveIn: 0, ...more,
});
const action = (kind, key, more) => ({ kind, key, wait: 0, hold: 0, on: true, fee: 0, ...more });
const event = (mode, more) => down({ style: "ring", left: false, members: 0, move: false, giveup: false, mode: { label: "Airdrop", style: "ring", actions: [], ...mode }, ...more });
const keys = (list) => list.map((entry) => entry.key).join(" ");
const main = (list) => keys(list.filter((entry) => entry.main));

test("times, distances and texts are written the way people read them", () => {
  assert.deepEqual([clock(0), clock(9), clock(1906), clock(3601), clock(-4)], ["0:00", "0:09", "31:46", "1:00:01", "0:00"]);
  assert.deepEqual(distance(640, locale), ["", "640", " m"]);
  assert.deepEqual(distance(1840, locale), ["", "1.8", " km"]);
  assert.deepEqual(distance(12400, locale), ["", "12", " km"]);
  assert.deepEqual(distance(640, { meters: "in {n} meters" }), ["in ", "640", " meters"]);
  assert.equal(fill("{n} of {all} {what}", { n: 1, all: 3 }), "1 of 3 {what}");
});

test("a button that can do nothing is not there", () => {
  assert.equal(keys(buttons(down(), 0, config)), "call gang move leave");
  assert.equal(keys(buttons(down({ medics: false, members: 0, giveup: false }), 0, config)), "move");
  assert.equal(keys(buttons(down({ canCall: false, move: false }), 0, config)), "gang leave");
  assert.equal(keys(buttons(event({ actions: [action("respawn", "respawn"), action("help", "call", { on: false })] }), 0, config)), "respawn");
  assert.equal(keys(buttons(event({ lives: 0, actions: [action("respawn", "respawn"), action("leave", "leave")] }), 0, config)), "leave");
});

test("a button an event turned off does not leave its key to somebody else", () => {
  const mode = { call: true, actions: [action("respawn", "respawn"), action("help", "call", { on: false })] };
  assert.equal(keys(buttons(event(mode), 0, config)), "respawn");
  assert.equal(keys(buttons(event({ ...mode, actions: [action("respawn", "respawn")] }), 0, config)), "respawn call");
});

test("the lives are on the button when the panel shows who did it", () => {
  const mode = { style: "battle", lives: 2, actions: [action("respawn", "respawn")] };
  assert.equal(buttons(event(mode, { killer: "Aruni Page" }), 0, config)[0].note, lives(mode, locale));
  assert.equal(buttons(event(mode), 0, config)[0].note, undefined);
});

test("a button that has to wait counts down and opens at the end", () => {
  const give = (gone, view) => buttons(down(view), gone, config).at(-1);
  assert.deepEqual([give(0).wait, give(0).time], [180, locale.again]);
  assert.equal(give(179.2).wait, 1);
  assert.deepEqual([give(180).wait, give(180).note, give(180).danger], [0, "$3,000", true]);
  assert.equal(buttons(down({ giveup: 0 }), 0, { ...config, giveup: 0 }).at(-1).note, undefined);
});

test("one button is lit at most: the one to press now", () => {
  assert.equal(main(buttons(down(), 0, config)), "call");
  assert.equal(main(buttons(down({ called: true, call: 60 }), 0, config)), "");
  assert.equal(main(buttons(down({ called: true }), 0, config)), "");
  assert.equal(main(buttons(down({ medics: false }), 0, config)), "gang");
  assert.equal(main(buttons(down({ medics: false, ring: 20 }), 0, config)), "");
  const actions = [action("respawn", "respawn", { wait: 10 }), action("help", "call"), action("leave", "leave")];
  assert.equal(main(buttons(event({ actions }), 0, config)), "call");
  assert.equal(main(buttons(event({ actions }), 10, config)), "respawn");
  assert.equal(main(buttons(event({ actions: [action("leave", "leave")] }), 0, config)), "");
});

test("the buttons of an event say what its script gave, and something useful without it", () => {
  const actions = [
    action("respawn", "respawn", { wait: 10, note: "At the harbour" }), action("leave", "leave", { hold: 3, fee: 500 }), action("help", "call"), action("custom", "vote", { label: "Vote", count: [1, 3] }),
  ];
  const list = buttons(event({ actions }), 0, config, { meters: 26 });
  assert.deepEqual(list.map((entry) => entry.title), [locale.respawn, locale.help, "Vote", locale.leave]);
  assert.deepEqual(list.map((entry) => entry.note), ["At the harbour", "26 m", "1/3", "$500"]);
  assert.deepEqual([list[0].wait, list[0].time], [10, undefined]);
  assert.equal(buttons(event({ style: "battle", actions }), 0, config)[0].time, "{time}");
});

test("an event that lets medics in has their button, unless one of its own is on that key", () => {
  assert.equal(keys(buttons(event({ call: true, actions: [action("help", "vote"), action("leave", "leave")] }), 0, config)), "vote call leave");
  assert.equal(buttons(event({ call: true, actions: [action("help", "call")] }), 0, config).length, 1);
  assert.equal(buttons(event({ call: false, actions: [action("help", "vote")] }), 0, config).length, 1);
});

test("the ring counts to the respawn, and shows the time without one", () => {
  const actions = [action("respawn", "respawn", { wait: 10 })];
  assert.deepEqual(ring(event({ actions }, { since: 4 }), 0), { kind: "until_back", seconds: 6, part: 0.6 });
  assert.equal(ring(event({ actions }, { since: 4 }), 6).kind, "ready");
  assert.deepEqual(ring(event({ actions, lives: 0 }, { since: 4 }), 2), { kind: "waiting", seconds: 6, part: 0 });
  assert.deepEqual(ring(event({}, { since: 60, left: 60 }), 30), { kind: "until_up", seconds: 30, part: 0.25 });
  assert.deepEqual([lives({}, locale), lives({ lives: 2 }, locale), lives({ lives: 0 }, locale)], [null, "Respawns left: 2", locale.no_lives]);
});

test("the time never goes below zero and counts up when nothing ends it", () => {
  assert.deepEqual(big(down(), 500), { down: true, seconds: 0 });
  assert.deepEqual(big(down({ left: false, since: 40 }), 2.4), { down: false, seconds: 42 });
});

test("the right side has the medics on duty, and how far one is after a call", () => {
  assert.deepEqual(side(down(), 640), { kind: "duty", value: 3 });
  assert.deepEqual(side(down({ medics: false }), false), { kind: "duty", value: 0 });
  assert.deepEqual(side(down({ called: true }), false), { kind: "duty", value: 3 });
  assert.deepEqual(side(down({ called: true }), 0), { kind: "near", value: 0 });
  assert.equal(side(down({ canCall: false }), 640).kind, null);
  assert.deepEqual([along(0, 1500), along(750, 1500), along(9000, 1500)], [0, 0.5, 1]);
});

test("with the dispatch the right side says where the call stands, only after one", () => {
  const called = down({ called: true });
  assert.deepEqual(side(called, 640, { kind: "coming", a: "Rosa Imani", b: 320 }), { kind: "near", value: 320, name: "Rosa Imani" });
  assert.deepEqual(side(called, 640, { kind: "coming", a: "Rosa Imani", b: false }), { kind: "coming", value: 0, name: "Rosa Imani" });
  assert.deepEqual(side(called, 640, { kind: "place", a: 2, b: 5 }), { kind: "place", value: 2 });
  assert.deepEqual(side(called, 640, { kind: "again" }), { kind: "again", value: 0 });
  assert.deepEqual(side(called, 640, null), { kind: "near", value: 640 });
  assert.deepEqual(side(down(), 640, { kind: "place", a: 2 }), { kind: "duty", value: 3 });
});

test("the page asks for the texts of the config, and for all of them", () => {
  const src = new URL("../src/", import.meta.url);
  const asked = new Set(["respawn", "help", "leave", "custom", "until_up", "until_back", "waiting", "ready"]);
  for (const name of ["dispatch", "history", "stats", "blacklist"]) asked.add(`tab_${name}`);
  for (const name of ["take", "pass", "more", "release"]) asked.add(`do_${name}`);
  for (const name of ["expired", "giveup", "respawn", "leave", "admin", "item", "script", "desk", "accepted", "helped", "nobody"]) asked.add(`end_${name}`);
  for (const file of readdirSync(src, { recursive: true }).map((name) => name.replaceAll("\\", "/"))) {
    if (!/\.(js|svelte)$/.test(file) || file.endsWith("mock.js")) continue;
    for (const [, key] of readFileSync(new URL(file, src), "utf8").matchAll(/\b(?:L|locale)\.(\w+)/g)) asked.add(key);
  }
  assert.deepEqual([...asked].sort(), Object.keys(locale).sort());
});
