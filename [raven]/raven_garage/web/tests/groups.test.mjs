import { test } from "node:test";
import assert from "node:assert/strict";
import { actionsFor, badgeOf, groupsOf, inTab, matches, refusedText, sortVehicles } from "../src/lib/vehicles.js";
import { mockLocale as t } from "../src/lib/mock.js";

const options = { spawn: 100, refuel: 200, repair: 500, trunk: 0, rename: 0, transfer: 1000, rent: 0 };
const car = (more) => ({ plate: "HWK 001", label: "Granger", role: "group", group: "HWK", state: "here", trunk: { used: 0, capacity: 10 }, ...more });
const ids = (v, kind = "garage", o = options) => actionsFor(v, kind, o).map((a) => a.id);

test("a member takes a gang vehicle out, but does not open its trunk, rename or rent it out", () => {
  assert.deepEqual(ids(car()), ["spawn", "refuel", "repair"]);
  assert.deepEqual(ids(car({ state: "elsewhere" })), ["spawn"]);
});

test("a vehicle a member may not take has no button and says why", () => {
  assert.deepEqual(ids(car({ no: "right" })), []);
  assert.deepEqual(ids(car({ no: "held", state: "out" }), "pound", { retrieve: 3000 }), []);
  assert.equal(refusedText(car({ no: "right" }), t), "Not for your rank");
  assert.equal(refusedText(car({ no: "away" }), t), "Not available right now");
  assert.equal(refusedText(car({ no: "held" }), t), "");
  assert.equal(refusedText(car(), t), "");
});

test("the badge says which gang and who has it", () => {
  assert.deepEqual(badgeOf(car({ with: "Anan", lent: "Boon" }), t, 0, 1), { kind: "group", text: "HWK", sub: "With Anan" });
  assert.equal(badgeOf(car({ lent: "Boon" }), t, 0, 1).sub, "Lent by Boon");
  assert.equal(badgeOf(car({ expires: 100 }), t, 0, 1).kind, "expires");
  assert.equal(badgeOf({ role: "owner" }, t, 0, 1), null);
});

test("every gang has a tab of its own", () => {
  const list = [car(), car({ plate: "B" }), car({ plate: "C", group: "ABC" }), { plate: "D", role: "owner" }];
  assert.deepEqual(groupsOf(list), [{ name: "ABC", count: 1 }, { name: "HWK", count: 2 }]);
  const seen = (tab) => list.filter((v) => inTab(v, tab, new Set(["B"]), v.plate === "D")).map((v) => v.plate);
  assert.deepEqual(seen("group:HWK"), ["HWK 001", "B"]);
  assert.deepEqual([seen("mine"), seen("ready"), seen("fav"), seen("all").length], [["D"], ["D"], ["B"], 4]);
  assert.deepEqual(groupsOf([{ plate: "D", role: "owner" }]), []);
});

test("search finds the gang and who has the vehicle, and what can be taken comes first", () => {
  assert.ok(matches(car({ with: "Anan" }), "hwk anan"));
  const sorted = sortVehicles([car({ no: "right", label: "A" }), car({ plate: "B", label: "B" })], "garage", options, new Set());
  assert.deepEqual(sorted.map((v) => v.plate), ["B", "HWK 001"]);
});
