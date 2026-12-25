import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as L from "../src/lib/logic.js";

const make = (more = {}) => ({
  features: { tickets: true, shop: true, welfare: true, ...more },
  rights: [{ name: "ticket_trade", bit: 0 }, { name: "shop_buy", bit: 1 }, { name: "welfare_take", bit: 2 }],
  types: [{ name: "gang", off: [], tiers: [{ name: "A", off: [] }, { name: "F", off: ["shop", "welfare"] }], ranks: [{ name: "leader", label: "Leader" }] }],
  goods: { items: "nui://x/items/", itemExt: ".png", cars: "nui://x/cars/", carExt: ".webp", times: 100 },
  deeds: ["ticket_trade", "ticket_in", "ticket_out", "bought", "welfare_open", "welfare_take"],
});
const gang = { id: 1, type: "gang", tier: "A", tickets: 0, welfare: true };
const t = Object.fromEntries([...readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8").matchAll(/^\s+(\w+) = "(.*)",$/gm)].map((m) => [m[1], m[2]]));
const me = { rank: 2, mask: 0 };

test("the tabs follow the switches, the tier and what the server sends", () => {
  assert.deepEqual(L.tabsOf(make(), gang, me), ["members", "shop", "welfare"]);
  assert.deepEqual(L.tabsOf(make({ shop: false }), gang, me), ["members", "tickets", "welfare"]);
  assert.deepEqual(L.tabsOf(make({ tickets: false, shop: false }), gang, me), ["members", "welfare"]);
  assert.deepEqual(L.tabsOf(make({ welfare: false }), gang, me), ["members", "shop"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, tier: "F" }, me), ["members", "tickets"]);
  assert.deepEqual(L.tabsOf(make(), { ...gang, tickets: undefined, welfare: undefined }, me), ["members"]);
});

test("buying needs the right and the switch", () => {
  assert.equal(L.mayBuy(make(), gang, { mask: 2 }), true);
  assert.equal(L.mayBuy(make(), gang, { mask: 5 }), false);
  assert.equal(L.mayBuy(make({ shop: false }), gang, { mask: 2 }), false);
});

test("a thing in words", () => {
  assert.equal(L.thingText({ kind: 1, name: "bread", label: "Bread", count: 1200 }), "1,200 Bread");
  assert.equal(L.thingText({ kind: 2, name: "money", label: "Cash", count: 25000 }), "$25,000 Cash");
  assert.equal(L.thingText({ kind: 3, name: "WEAPON_BAT", label: "Baseball Bat", count: 1 }), "Baseball Bat");
  assert.equal(L.thingText({ kind: 3, name: "WEAPON_BAT", count: 3 }), "3 WEAPON_BAT");
  assert.equal(L.thingText({ kind: 4, name: "sultan", label: "Sultan", count: 1, plate: "ABC 123" }), "Sultan, ABC 123");
});

test("how often something can be bought or handed in", () => {
  assert.deepEqual([L.timesOf(make(), 15, 340), L.timesOf(make(), 1, 5000), L.timesOf(make(), 60, 59), L.timesOf(make(), 60, -1)], [22, 100, 0, 0]);
  assert.deepEqual([L.outMost({ kind: 3, count: 4 }), L.outMost({ kind: 2, count: 4000 })], [1, 4000]);
});

test("the way to the next level fills between the two", () => {
  const levels = [{ signs: 3, open: true }, { signs: 6 }, { signs: 10, low: true, tier: "S" }];
  assert.deepEqual([0, 1, 2].map((i) => L.levelFill(levels, i, 4)), [1, 1 / 3, 0]);
  assert.equal(L.levelFill([{ signs: 3 }], 0, 0), 0);
  assert.deepEqual(levels.map((level) => L.levelState(level, 4, t)), ["Reached", "4 of 6 signed", "From tier S"]);
  assert.equal(L.levelState({ signs: 9, low: true }, 4, t), t.welfare_tier);
});

test("the history of the shop and the welfare", () => {
  const text = (what, more) => L.deedText(make(), { what, ...more }, t, {});
  assert.equal(text(1, { who: "1:scrap:120", thing: { kind: 1, label: "Scrap", count: 120 }, after: "1200" }), "120 Scrap handed in, 1,200 tickets more");
  assert.equal(text(2, { after: "50" }), "50 tickets more");
  assert.equal(text(2, { after: "50", who: "The harbour run" }), "50 tickets more: The harbour run");
  assert.equal(text(3, { after: "10" }), "10 tickets less");
  assert.equal(text(4, { thing: { kind: 4, label: "Burrito", count: 1, plate: "HWK 1" }, before: "gang", after: "320" }), "Burrito, HWK 1 bought for 320 tickets");
  assert.equal(text(5, { after: "2" }), "Welfare level 2 reached");
  assert.equal(text(6, { thing: { kind: 2, label: "Cash", count: 500 } }), "$500 Cash taken out of the welfare store");
});

test("the pictures come from the shop when the vaults and the garage are off", () => {
  assert.deepEqual(L.itemPictures(make(), "Bread"), ["nui://x/items/Bread.png", "nui://x/items/bread.png"]);
  assert.deepEqual(L.carPictures(make(), { code: "sultan" }), ["nui://x/cars/sultan.webp"]);
  assert.deepEqual(L.itemPictures({ ...make(), vault: { images: "nui://y/", ext: ".webp" } }, "bread"), ["nui://y/bread.webp"]);
});
