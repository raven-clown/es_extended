import test from "node:test";
import assert from "node:assert/strict";
import { affordable, bill, fewer, filled, fits, ladder, missing, most, nextLevel, onShelf, pace, room, stroke, thingCount, toneOf, track, worth } from "../src/lib/rules.js";
import { board, day, digits, fill, month, num } from "../src/lib/format.js";
import { drawingName } from "../src/lib/drawings.js";

const names = (list) => list.map((good) => good.name);
const at = (year, month_, date) => new Date(year, month_ - 1, date, 12).getTime() / 1000;

test("a good without a picture is drawn as what it is", () => {
  const drawn = ["food_water", "food_bread", "water", "tool_phone", "tool_radio", "tool_fixkit", "med_bandage", "med_kit"].map((name) => drawingName({ name }));
  assert.deepEqual(drawn, ["drink", "food", "drink", "phone", "radio", "tools", "health", "health"]);
});

test("only the bank costs a tax, and it is rounded up to whole money", () => {
  assert.deepEqual(bill(45, "cash", 5), { sum: 45, tax: 0, total: 45 });
  assert.deepEqual(bill(45, "bank", 5), { sum: 45, tax: 3, total: 48 });
  assert.deepEqual(bill(100, "bank", 7), { sum: 100, tax: 7, total: 107 });
  assert.deepEqual(bill(100, "bank", 0), { sum: 100, tax: 0, total: 100 });
  assert.equal(bill(worth([{ good: { price: 15 }, times: 3 }, { good: { price: 101 }, times: 2 }]), "bank", 5).total, 247 + 13);
});

const bread = { n: 1, kind: "item", name: "bread", count: 1, price: 10, max: 100, weight: 0.1, limit: 40 };
const crate = { n: 2, kind: "item", name: "bread", count: 10, price: 90, max: 100, weight: 0.1, limit: 40 };
const brick = { n: 3, kind: "item", name: "brick", count: 1, price: 5, max: 100, weight: 3 };
const bat = { n: 4, kind: "weapon", name: "WEAPON_BAT", count: 1, price: 400, max: 1 };
const bag = (weight, max, have = []) => ({ weight, max, have: new Map(have) });

test("the room of a good counts the rest of the cart and what is in the bag", () => {
  assert.equal(room(brick, [], bag(0, 30), true), 10);
  assert.equal(room(brick, [], bag(0.5, 30), true), 9);
  assert.equal(room(brick, [{ good: brick, times: 4 }], bag(0, 30), true), 10);
  assert.equal(room(brick, [{ good: bread, times: 1 }], bag(0, 30), true), 9);
  assert.equal(room(brick, [], bag(0, null), true), 100);
  assert.equal(room(brick, [], bag(40, 30), true), 0);
  assert.equal(room(brick, [], bag(0, 30), false), 1);
  assert.equal(room(bread, [], bag(0, 0.3), true), 2);
});

test("two goods of the same item share its limit", () => {
  assert.equal(room(bread, [], bag(0, null, [[1, 12]]), true), 28);
  assert.equal(room(bread, [{ good: crate, times: 3 }], bag(0, null, [[1, 5], [2, 5]]), true), 5);
  assert.equal(room(crate, [{ good: bread, times: 5 }], bag(0, null, [[1, 5], [2, 5]]), true), 3);
  assert.equal(room(bread, [], bag(0, null, [[1, 50]]), true), 0);
});

test("a weapon is there once", () => {
  assert.equal(room(bat, [], bag(0, 1), true), 1);
  assert.equal(room(bat, [], bag(0, 1, [[4, 1]]), true), 0);
  assert.equal(room(bat, [{ good: { ...bat, n: 5 }, times: 1 }], bag(0, 1), true), 0);
});

test("a cart that fitted does not when the bag fills up", () => {
  const cart = [{ good: bread, times: 5 }, { good: brick, times: 2 }];
  assert.equal(fits(cart, bag(20, 30), true), true);
  assert.equal(fits(cart, bag(25, 30), true), false);
  assert.equal(fits([], bag(50, 30), true), true);
});

test("holding a button gets faster and never takes the last one away", () => {
  assert.equal(pace(0).wait, 380);
  assert.equal(pace(1).wait > pace(8).wait, true);
  assert.equal(pace(500).wait, 45);
  assert.deepEqual([pace(0).step, pace(14).step, pace(30).step], [1, 5, 10]);
  assert.equal(fewer(7, 5, true, 0), 2);
  assert.equal(fewer(3, 5, true, 0), 1);
  assert.equal(fewer(1, 1, true, 0), 1);
  assert.equal(fewer(1, 1, false, 0), 0);
  assert.equal(fewer(1, 1, false, 1), 1);
});

test("a balance with decimals never pays more than its whole money", () => {
  assert.equal(missing(47.99, 48), 1);
  assert.equal(missing(48.01, 48), 0);
  assert.equal(missing(undefined, 48), 48);
});

test("the most that can be paid counts the tax and the rest of the cart", () => {
  assert.equal(affordable(bread, [], 100, 52, "cash", 5), 5);
  assert.equal(affordable(bread, [], 100, 52, "bank", 5), 4);
  assert.equal(affordable(bread, [], 3, 5000, "cash", 5), 3);
  assert.equal(affordable(bread, [], 100, 0, "cash", 5), 0);
  assert.equal(affordable(bread, [{ good: bread, times: 90 }, { good: brick, times: 4 }], 100, 52, "cash", 5), 3);
  assert.equal(most({ max: 20 }, true), 20);
  assert.equal(most({ max: 20 }, false), 1);
});

test("a search looks at the shown name, inside the category", () => {
  const goods = [
    { name: "bread", label: "Bread", category: "food" },
    { name: "water", label: "Water", category: "drink" },
    { name: "WEAPON_BAT", category: "tools" },
  ];
  assert.deepEqual(names(onShelf(goods, null, " WAT ")), ["water"]);
  assert.deepEqual(names(onShelf(goods, "food", "wat")), []);
  assert.deepEqual(names(onShelf(goods, "food", "")), ["bread"]);
  assert.deepEqual(names(onShelf(goods, null, "bat")), ["WEAPON_BAT"]);
  assert.deepEqual(names(filled([{ name: "drink" }, { name: "empty" }, { name: "food" }], goods)), ["drink", "food"]);
});

test("the gang shop goes up level by level", () => {
  const steps = ladder([{ name: "c", level: 3 }, { name: "a" }, { name: "b", level: 1 }, { name: "d", level: 3 }]);
  assert.deepEqual(steps.map((step) => [step.level, names(step.goods)]), [[0, ["a"]], [1, ["b"]], [3, ["c", "d"]]]);
});

test("the line of the welfare fills between two levels", () => {
  const levels = [{ signs: 3, open: true }, { signs: 6, open: true }, { signs: 10 }, { signs: 15, low: true }];
  assert.deepEqual(track(levels, 7), [1, 1, 0.25, 0]);
  assert.deepEqual(track(levels, 0), [0, 0, 0, 0]);
  assert.deepEqual(track([{ signs: 0 }, { signs: 2 }], 1), [1, 0.5]);
  assert.deepEqual(nextLevel(levels, 7), { level: 3, more: 3 });
  assert.equal(nextLevel([{ signs: 3, open: true }, { signs: 9, low: true }], 5), null);
});

test("money is written as money and a single thing without its number", () => {
  const money = (n) => `$${num(n)}`;
  assert.equal(thingCount({ kind: "account", count: 15000 }, money, num), "$15,000");
  assert.equal(thingCount({ kind: "item", count: 1200 }, money, num), "1,200");
  assert.equal(thingCount({ kind: "vehicle", count: 1 }, money, num), "");
});

test("a gang color too dark for the page is lifted, a wrong one is grey", () => {
  assert.equal(toneOf("#ce702e"), "206, 112, 46");
  assert.equal(toneOf("000000"), "78, 78, 78");
  assert.equal(toneOf(undefined), "138, 146, 160");
  assert.equal(toneOf("red; }"), "138, 146, 160");
});

test("a name is always signed the same way and never leaves the box", () => {
  const people = ["May Sutherland", "Theo Barnes", "สมชาย ใจดี", "", "M".repeat(200)];
  for (const name of people) {
    const path = stroke(name);
    assert.equal(path, stroke(name));
    assert.match(path, /^[MCSL\d. -]+$/);
    for (const n of path.match(/-?\d+(\.\d+)?/g)) assert.ok(Number(n) >= -10 && Number(n) <= 130, `${name}: ${n}`);
  }
  assert.equal(new Set(people.map(stroke)).size, people.length);
});

test("texts, numbers and dates", () => {
  assert.equal(fill("Bank tax %s%%", 5), "Bank tax 5%");
  assert.equal(fill("%s more until level %s", 2, 3), "2 more until level 3");
  assert.equal(digits("0a12b3"), "123");
  assert.equal(digits("99999999"), "999999");
  const months = ["January", "February"];
  assert.equal(day(at(2026, 2, 3), months, at(2026, 1, 1)), "3 February");
  assert.equal(day(at(2027, 1, 3), months, at(2026, 1, 1)), "3 January 2027");
  assert.equal(day(0, months), "");
  assert.equal(month(202602, months), "February 2026");
  assert.equal(month(202613, months), "");
  assert.equal(month(undefined, months), "");
  assert.equal(board("*", "Citizens"), "Citizens");
  assert.equal(board("Street gang", "Citizens"), "Street gang");
  assert.equal(board(null, "Citizens"), "");
});
