import { test } from "node:test";
import assert from "node:assert/strict";
import { actionOf, allOf, amountFor, clickOf, destination, keyIs, moveRefusal, noRight, sendToAfter, slotsUsed, tileRefusal } from "../src/lib/moves.js";

const OPEN = { items: { type: "blacklist", list: [] }, weapons: { type: "blacklist", list: [] }, accounts: { type: "whitelist", list: ["black_money"] } };
const FREE = { items: {}, weapon: {} };
const box = (more = {}) => ({ id: "a", block: OPEN, items: [], ...more });
const item = (name, count = 1, more = {}) => ({ name, count, type: "items", ...more });

test("a click goes to the chosen place and from there back", () => {
  const two = [box(), box({ id: "b" })];
  assert.equal(destination("primary", "primary", two), "second");
  assert.equal(destination("second", "primary", two), "primary");
  assert.equal(destination("primary", "third", two), "third");
  assert.equal(destination("second", "third", two), "third");
  assert.equal(destination("third", "third", two), "primary");
  assert.equal(destination("primary", "third", [box()]), "second", "the second vault was closed");
  assert.equal(destination("primary", "primary", []), null);
});

test("the chosen vault stays the same one when the other is closed", () => {
  assert.equal(sendToAfter("third", 1), "second");
  assert.equal(sendToAfter("second", 1), "primary");
  assert.equal(sendToAfter("second", 2), "second");
  assert.equal(sendToAfter("third", 2), "primary");
  assert.equal(sendToAfter("primary", 1), "primary");
});

test("a list without the right is told apart from a single item that is not allowed", () => {
  const give = box({ info: { rights: { put: true, take: false } } });
  const look = box({ info: { rights: { put: false, take: false } } });
  assert.equal(noRight([give], "second"), true);
  assert.equal(noRight([give], "primary"), false);
  assert.equal(noRight([look], "primary"), true);
  assert.equal(noRight([look, give], "primary"), false);
  assert.equal(noRight([box({ access: { put: false } })], "primary"), false);
  assert.equal(noRight([], "primary"), false);
});

test("a move is a put, a take or a pass", () => {
  assert.equal(actionOf("primary", "third"), "put");
  assert.equal(actionOf("second", "primary"), "take");
  assert.equal(actionOf("second", "third"), "pass");
  assert.equal(actionOf("second", "second"), null);
});

test("the rights and the block of both vaults count", () => {
  const money = item("money", 5, { type: "accounts" });
  assert.equal(moveRefusal([box()], FREE, item("bread"), "primary", "second"), null);
  assert.ok(moveRefusal([box()], FREE, money, "primary", "second"));
  assert.equal(moveRefusal([box({ info: { rights: { put: false, take: true } } })], FREE, item("bread"), "primary", "second"), "put");
  assert.equal(moveRefusal([box({ info: { rights: { put: true, take: false } } })], FREE, item("bread"), "second", "primary"), "take");
  const closed = box({ id: "b", block: { ...OPEN, items: { type: "whitelist", list: ["iron"] } } });
  assert.ok(moveRefusal([box(), closed], FREE, item("bread"), "second", "third"));
  assert.equal(moveRefusal([box(), closed], FREE, item("iron"), "second", "third"), null);
});

test("a tile of the bag is refused only when no vault takes it", () => {
  const closed = box({ block: { ...OPEN, items: { type: "whitelist", list: ["iron"] } } });
  assert.ok(tileRefusal([closed], FREE, item("bread"), "primary"));
  assert.equal(tileRefusal([closed, box({ id: "b" })], FREE, item("bread"), "primary"), null);
  assert.equal(tileRefusal([], FREE, item("bread"), "primary"), null);
});

test("shift, ctrl and alt move what the config says", () => {
  const clicks = { shift: "all", ctrl: "half", alt: "one" };
  assert.equal(clickOf({ shiftKey: true }, clicks), "all");
  assert.equal(clickOf({ ctrlKey: true }, clicks), "half");
  assert.equal(clickOf({ altKey: true }, { ...clicks, alt: false }), null);
  assert.equal(clickOf({}, clicks), null);
  assert.equal(amountFor(item("bread", 7), "all"), 7);
  assert.equal(amountFor(item("bread", 7), "half"), 3);
  assert.equal(amountFor(item("bread", 1), "half"), 1);
  assert.equal(amountFor(item("bread", 7), "one"), 1);
  assert.equal(amountFor(item("WEAPON_BAT", 0, { type: "weapon" }), "all"), 1);
  assert.equal(amountFor(item("bread", 0), "all"), 0);
});

test("storing everything leaves favorites and what the vault refuses", () => {
  const bag = [item("bread", 5), item("phone"), item("money", 9, { type: "accounts" }), item("black_money", 4, { type: "accounts" }), item("WEAPON_BAT", 0, { type: "weapon", slot: 1 }), item("WEAPON_BAT", 0, { type: "weapon", slot: 2 }), item("VIP", 1, { type: "custom" })];
  const go = { boxes: [box()], bound: FREE, from: "primary", to: "second", favorites: ["items::phone"] };
  const names = (list) => list.map((i) => i.name);
  assert.deepEqual(names(allOf(bag, { ...go, rules: { items: true, accounts: true, weapon: true, favorites: false } })), ["bread", "black_money", "WEAPON_BAT"]);
  assert.deepEqual(names(allOf(bag, { ...go, rules: { items: true, accounts: false, weapon: false, favorites: true } })), ["bread", "phone"]);
  assert.deepEqual(names(allOf([item("phone")], { ...go, from: "second", to: "primary", rules: { items: false } })), ["phone"], "the rules are for the bag");
});

test("money takes no slot and weapons of one name take one", () => {
  assert.equal(slotsUsed([item("bread"), item("iron"), item("black_money", 5, { type: "accounts" }), item("WEAPON_BAT", 0, { type: "weapon", slot: 1 }), item("WEAPON_BAT", 0, { type: "weapon", slot: 2 })]), 3);
});

test("a key works on another keyboard layout too", () => {
  assert.equal(keyIs({ key: "r", code: "KeyR" }, "R"), true);
  assert.equal(keyIs({ key: "พ", code: "KeyR" }, "R"), true);
  assert.equal(keyIs({ key: "!", code: "Digit1" }, "1"), true);
  assert.equal(keyIs({ key: "t", code: "KeyT" }, "R"), false);
  assert.equal(keyIs({ key: "r", code: "KeyR" }, false), false);
});
