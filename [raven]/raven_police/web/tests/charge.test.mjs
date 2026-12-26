import assert from "node:assert/strict";
import { test } from "node:test";
import { bill, brief, choices, clamp, left, listOf, money, placed, places, remains, sentence, term } from "../src/lib/charge.js";

const L = { money: "${n}", and_more: "and {n} more", endless: "Without an end", day_left: "1 day left", days_left: "{n} days left", hour_left: "1 hour left", hours_left: "{n} hours left" };
const charges = [
  { label: "Robbery", group: 1, fine: 50000, minutes: 30 }, { label: "Speeding", group: 2, fine: 2001, minutes: 0 }, { label: "Theft", group: 1, fine: 10000, minutes: 15, off: true },
  { label: "Riot", group: 2, fine: 990000, minutes: 100 },
];
const config = { charges, charge: { fine: 1000000, change: { least: 50, most: 150 } }, jail: { least: 5, most: 120 } };

test("the sum stays under the caps, and so does what an officer may make of it", () => {
  assert.deepEqual(sentence(config, [1, 2]), { fine: 52001, minutes: 30, fines: { least: 26001, most: 78001 }, times: { least: 15, most: 45 } });
  assert.deepEqual(sentence(config, [1, 4]), { fine: 1000000, minutes: 120, fines: { least: 520000, most: 1000000 }, times: { least: 65, most: 120 } });
  assert.deepEqual(sentence(config, []), { fine: 0, minutes: 0, fines: { least: 0, most: 0 }, times: { least: 0, most: 0 } });
  assert.deepEqual([clamp("9", { least: 10, most: 20 }), clamp("", { least: 10, most: 20 }), clamp("99", { least: 10, most: 20 }), clamp("15", { least: 10, most: 20 })], [10, 10, 20, 15]);
});

test("a charge without time sends nobody to jail, a short one lasts the least there is", () => {
  assert.deepEqual([term(0, config.jail), term(2, config.jail), term(50, config.jail), term(500, config.jail)], [0, 5, 50, 120]);
});

test("a place keeps its number when another one is turned off, and does not take a longer time than it is made for", () => {
  const list = places([{ label: "Old", most: 0, enable: false }, { label: "Prison", most: 0, enable: true }, { label: "Cells", most: 20, enable: true }], 21);
  assert.deepEqual(list.map((place) => [place.index, place.fits]), [[2, true], [3, false]]);
});

test("the list by group, by stars, and by what is typed, never one that is turned off", () => {
  const of = (group, text = "", stars = {}) => choices(charges, { group, text, stars }).map((charge) => charge.index);
  assert.deepEqual([of(1), of(2), of(0, "", { 2: true, 3: true }), of(1, " sPeed "), of(0, "zzz")], [[1], [2, 4], [2], [2], []]);
});

test("charges and places are numbers, or the code of one that is gone", () => {
  assert.deepEqual([brief([1, 2, 4], charges, L), brief([2], charges, L), brief(["old"], charges, L), brief({}, charges, L), brief([99], charges, L)], ["Robbery and 2 more", "Speeding", "old", "", ""]);
  assert.deepEqual([placed(1, [{ label: "Prison" }]), placed("old", []), placed(5, []), placed(undefined, [])], ["Prison", "old", "", ""]);
  assert.deepEqual([listOf({}), listOf(undefined), money(1234567, L), money(undefined, L)], [[], [], "$1,234,567", "$0"]);
});

test("what became of the money", () => {
  const of = (row) => bill({ fine: 100, ...row });
  assert.deepEqual([of({ owed: 100 }), of({ owed: 40, paid: 60, bill: 3 }), of({ paid: 100, bill: 3 }), of({ paid: 30 }), of({ bill: 3 }), of({}), bill({ fine: 0 })], ["owed", "part", "paid", "cash", "cancelled", "broke", null]);
});

test("the time of somebody who is away waits, unless it goes on without them", () => {
  assert.deepEqual([left({ id: 4, left: 60 }, 20, false), left({ left: 60 }, 20, false), left({ left: 60 }, 20, true), left({ id: 4, left: 60 }, 90, false)], [40, 60, 40, 0]);
});

test("how long a warrant still stands", () => {
  const at = (seconds) => remains(1000 + seconds, 1000, L);
  assert.deepEqual([remains(undefined, 1000, L), at(-5), at(3600), at(7300), at(86400), at(3 * 86400 - 60)], ["Without an end", "1 hour left", "1 hour left", "3 hours left", "1 day left", "3 days left"]);
});
