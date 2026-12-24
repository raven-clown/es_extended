import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as L from "../src/lib/logic.js";
import { ART, drawingOf } from "../src/lib/art.js";

const RIGHTS = ["car_take", "car_put", "car_remove", "car_rules", "car_lock"];
const mask = (...names) => names.reduce((sum, name) => sum + 2 ** RIGHTS.indexOf(name), 0);
const names = ["cars", "carLend", "carGive", "carRules", "carLock", "carHistory"];
const make = (...off) => ({
  features: Object.fromEntries(names.map((name) => [name, !off.includes(name)])),
  rights: RIGHTS.map((name, bit) => ({ name, bit })),
  types: [{ name: "gang", off: [], tiers: [{ name: "A", off: [] }, { name: "F", off: ["cars"] }], ranks: [{ name: "leader", label: "Leader" }, { name: "deputy", label: "Deputy" }, { name: "member", label: "Member" }] }],
  cars: { images: "nui://x/", ext: ".png", list: ["lent", "given", "back", "out", "in"] },
});
const gang = { id: 1, type: "gang", tier: "A", cars: 8 };
const t = Object.fromEntries([...readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8").matchAll(/^\s+(\w+) = "(.*)",$/gm)].map((m) => [m[1], m[2]]));
const dates = { stamp: (at) => `at ${at}` };
const lent = { plate: "A 1", state: "garage", by: "Bob" };
const given = { ...lent, given: true };

test("the tab needs the garage, the switch and a tier with vehicles", () => {
  const me = { rank: 2, mask: 0 };
  assert.deepEqual(L.tabsOf(make(), gang, me), ["members", "cars"]);
  assert.deepEqual(L.tabsOf(make("cars"), gang, me), ["members"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, tier: "F" }, me), ["members"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, cars: undefined }, me), ["members"]);
  assert.deepEqual(L.tabsOf({ ...make(), cars: undefined }, gang, me), ["members"]);
});

test("buttons follow the rights, the switches and the lock", () => {
  const all = { mask: mask(...RIGHTS) };
  assert.deepEqual(L.carActions(make(), gang, all, given), { rules: true, lock: true, back: true });
  assert.deepEqual(L.carActions(make(), gang, all, lent), { rules: true, lock: false, back: true });
  assert.deepEqual(L.carActions(make(), gang, all, { ...given, locked: true }), { rules: true, lock: false, back: false });
  assert.deepEqual(L.carActions(make("carRules", "carLock"), gang, all, given), { rules: false, lock: false, back: true });
  assert.deepEqual(L.carActions(make(), gang, { mask: 0 }, given), { rules: false, lock: false, back: false });
  assert.deepEqual(L.carActions(make(), gang, null, given), { rules: false, lock: false, back: false });
});

test("who lent a vehicle takes it back wherever it is, a given one has to stand in a garage", () => {
  const nobody = { mask: 0 };
  assert.equal(L.carActions(make(), gang, nobody, { ...lent, mine: true, state: "out" }).back, true);
  assert.equal(L.carActions(make(), gang, { mask: mask("car_remove") }, { ...given, state: "out" }).back, false);
});

test("a vehicle goes in with the right and one way that is on", () => {
  const me = { mask: mask("car_put") };
  assert.equal(L.mayPut(make(), gang, me), true);
  assert.equal(L.mayPut(make("carLend"), gang, me), true);
  assert.equal(L.mayPut(make("carLend", "carGive"), gang, me), false);
  assert.equal(L.mayPut(make(), gang, { mask: 0 }), false);
});

test("the rule in words", () => {
  const who = (car) => L.carWho(make(), gang, car, t);
  assert.equal(who({}), "Everybody with the right");
  assert.equal(who({ least: 1 }), "Only the leader");
  assert.equal(who({ least: 1, people: [4] }), "The leader and 1 more");
  assert.equal(who({ least: 2, people: [] }), "Deputy and higher");
  assert.equal(who({ least: 2, people: [4, 5] }), "Deputy and higher, and 2 more");
});

test("only those the rule leaves out can be chosen beside it", () => {
  const members = [{ n: 1, rank: 1, joined: 1 }, { n: 2, rank: 2, joined: 1 }, { n: 3, rank: 3, joined: 5 }, { n: 4, rank: 3, joined: 2 }, { n: 5, rank: 2, reserve: true, joined: 1 }];
  assert.deepEqual(L.carOthers(members, 2).map((m) => m.n), [5, 4, 3]);
  assert.deepEqual(L.carOthers(members, 0), []);
});

test("where a vehicle is", () => {
  assert.deepEqual(L.carNow({ state: "out", with: "Tom", since: 5, last: "May" }, t, dates), { top: "Tom", small: "at 5", out: true });
  assert.deepEqual(L.carNow({ state: "out", last: "May" }, t, dates), { top: "Outside", small: "Last May", out: true });
  assert.deepEqual(L.carNow({ state: "garage", place: "Legion" }, t, dates), { top: "In the garage", small: "Legion" });
  assert.equal(L.carNow({ state: "pound", last: "May" }, t, dates).top, "At the pound");
  assert.equal(L.carName({ plate: "A 1" }), "A 1");
  assert.equal(L.carName({ plate: "A 1", label: "Sultan", name: "Mine" }), "Mine");
});

test("the history of a vehicle in words", () => {
  const say = (row) => L.rideText(make(), row, t);
  assert.deepEqual(say({ what: 4, place: "Legion", engine: 94, body: 88 }), { text: "Taken out", small: "Legion, Engine 94%, body 88%" });
  assert.deepEqual(say({ what: 4, place: "Legion" }), { text: "Taken out", small: "Legion" });
  assert.deepEqual(say({ what: 3, who: "Bob", place: "left", engine: 9, body: 9 }), { text: "Taken out of the gang, it is with Bob", small: "Left the gang" });
  assert.equal(say({ what: 3, who: "Bob", place: "taken" }).small, "");
});

test("pictures are looked up like in the garage, and every class has a drawing", () => {
  assert.deepEqual(L.carPictures(make(), { code: "SULTAN" }), ["nui://x/SULTAN.png", "nui://x/sultan.png"]);
  assert.deepEqual(L.carPictures(make(), {}), []);
  for (let kind = 0; kind < 23; kind++) assert.ok(ART[drawingOf({ class: kind })], String(kind));
  assert.equal(drawingOf({ type: "heli" }), "heli");
  assert.equal(drawingOf({}), "sedan");
});

test("reading a list again keeps the older pages that were opened", () => {
  const rows = (...ids) => ids.map((id) => ({ id }));
  const old = { rows: rows(9, 8, 7, 6, 5, 4), more: 4 };
  assert.deepEqual(L.joined(old, { rows: rows(10, 9, 8), more: 8 }), { rows: rows(10, 9, 8, 7, 6, 5, 4), more: 4 });
  assert.deepEqual(L.joined({ rows: rows(9, 8), more: 8 }, { rows: rows(9, 8), more: 8 }), { rows: rows(9, 8), more: 8 });
  // More came than fit on a page, so there would be a hole
  assert.deepEqual(L.joined(old, { rows: rows(30, 29, 28), more: 28 }), { rows: rows(30, 29, 28), more: 28 });
  assert.deepEqual(L.joined({ rows: [], more: false }, { rows: [], more: false }), { rows: [], more: false });
});
