import test from "node:test";
import assert from "node:assert/strict";
import { affordable, bill, filled, ladder, missing, most, nextLevel, onShelf, stroke, thingCount, toneOf, track } from "../src/lib/rules.js";
import { day, digits, fill, month, num } from "../src/lib/format.js";

const names = (list) => list.map((good) => good.name);
const at = (year, month_, date) => new Date(year, month_ - 1, date, 12).getTime() / 1000;

test("only the bank costs a tax, and it is rounded up to whole money", () => {
  assert.deepEqual(bill({ price: 15 }, 3, "cash", 5), { sum: 45, tax: 0, total: 45 });
  assert.deepEqual(bill({ price: 15 }, 3, "bank", 5), { sum: 45, tax: 3, total: 48 });
  assert.deepEqual(bill({ price: 100 }, 1, "bank", 7), { sum: 100, tax: 7, total: 107 });
  assert.deepEqual(bill({ price: 100 }, 1, "bank", 0), { sum: 100, tax: 0, total: 100 });
});

test("a balance with decimals never pays more than its whole money", () => {
  assert.equal(missing(47.99, 48), 1);
  assert.equal(missing(48.01, 48), 0);
  assert.equal(missing(undefined, 48), 48);
});

test("the most that can be bought counts the tax and is at least one", () => {
  assert.equal(affordable({ price: 10 }, 100, 52, "cash", 5), 5);
  assert.equal(affordable({ price: 10 }, 100, 52, "bank", 5), 4);
  assert.equal(affordable({ price: 10 }, 3, 5000, "cash", 5), 3);
  assert.equal(affordable({ price: 10 }, 100, 0, "cash", 5), 1);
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
  assert.equal(month("2026-02", months), "February 2026");
  assert.equal(month("winter", months), "winter");
});
