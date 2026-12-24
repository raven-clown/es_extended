import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as L from "../src/lib/logic.js";

const make = (vault = true) => ({
  features: { vault, vaultHistory: vault },
  rights: [{ name: "vault_open", bit: 3 }],
  types: [{ name: "gang", off: [], tiers: [{ name: "A", off: [] }, { name: "F", off: ["vault"] }], ranks: [{ name: "leader", label: "Leader" }, { name: "deputy", label: "Deputy" }] }],
  vault: { images: "nui://x/items/", ext: ".png" },
});
const gang = { id: 1, type: "gang", tier: "A", vault: true };
const t = Object.fromEntries([...readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8").matchAll(/^\s+(\w+) = "(.*)",$/gm)].map((m) => [m[1], m[2]]));

test("the tab needs the switch, the resource, the tier and the right", () => {
  const me = { rank: 2, mask: 8 };
  assert.deepEqual(L.tabsOf(make(), gang, me), ["members", "vault"]);
  assert.deepEqual(L.tabsOf(make(), gang, { rank: 2, mask: 0 }), ["members"]);
  assert.deepEqual(L.tabsOf(make(false), gang, me), ["members"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, vault: undefined }, me), ["members"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, tier: "F" }, me), ["members"]);
  assert.deepEqual(L.tabsOf({ ...make(), vault: undefined }, gang, me), ["members"]);
});

test("who may open a vault in words", () => {
  assert.equal(L.vaultWho(make(), gang, {}, t), "Everybody with the right");
  assert.equal(L.vaultWho(make(), gang, { least: 2 }, t), "Deputy and higher");
  assert.equal(L.vaultWho(make(), gang, { least: 1 }, t), "Only the leader");
});

test("a vault without a limit says only what is in it", () => {
  assert.equal(L.usedText(1200, 3000, t), "1,200 of 3,000");
  assert.equal(L.usedText(23, undefined, t), "23");
});

test("how full a vault is stays between nothing and all", () => {
  assert.deepEqual([L.fullOf(30, 60), L.fullOf(90, 60), L.fullOf(-1, 60), L.fullOf(5, 0), L.fullOf(undefined, 60)], [0.5, 1, 0, 0, 0]);
});

test("a line of the history", () => {
  assert.deepEqual(L.storedText({ act: 1, kind: 1, amount: 1200, by: "Ann" }, t), { text: "Put in", count: "+1,200", add: true, by: "Ann" });
  assert.deepEqual(L.storedText({ act: 2, kind: 2, amount: 5000, staff: true }, t), { text: "Taken out", count: "-$5,000", add: false, by: "Staff" });
  assert.equal(L.storedText({ act: 3, kind: 3, amount: 1 }, t).by, t.by_script);
  assert.equal(L.storedText({ act: 4, kind: 1, amount: 1 }, t).add, true);
  assert.equal(L.storedText({ act: 9, kind: 1, amount: 1 }, t).text, "");
});

test("what is left of the day", () => {
  assert.deepEqual(L.dayLeft([{ what: "weapons", most: 2, left: 0 }, { what: "accounts", most: 10000, left: 2000 }], t), [
    { what: "weapons", label: "Weapons", text: "0 of 2", none: true },
    { what: "accounts", label: "Money", text: "$2,000 of $10,000", none: false },
  ]);
  assert.deepEqual(L.dayLeft(undefined, t), []);
});

test("pictures of items are only looked for in the folder of the config", () => {
  assert.deepEqual(L.itemPictures(make(), "WEAPON_BAT"), ["nui://x/items/WEAPON_BAT.png", "nui://x/items/weapon_bat.png"]);
  assert.deepEqual(L.itemPictures(make(), "../a b"), ["nui://x/items/..%2Fa%20b.png"]);
  assert.deepEqual(L.itemPictures({ vault: { images: "" } }, "bread"), []);
  assert.deepEqual(L.itemPictures({}, "bread"), []);
});
