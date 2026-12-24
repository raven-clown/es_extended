import { test } from "node:test";
import assert from "node:assert/strict";
import * as R from "../src/lib/rules.js";

test("a number is shown like the pattern", () => {
  assert.equal(R.showNumber("0812345678", "08#-###-####"), "081-234-5678");
  assert.equal(R.showNumber("911", "08#-###-####"), "911");
  assert.equal(R.fill("%s of %s", 3, 60), "3 of 60");
});

test("what is left of a shop", () => {
  assert.deepEqual(R.restOf(3600000), [1, 0]);
  assert.deepEqual(R.restOf(3601200), [1, 0]);
  assert.deepEqual(R.restOf(5.2 * 3600000), [5, 12]);
  assert.deepEqual(R.restOf(61 * 60000), [1, 1]);
  assert.deepEqual(R.restOf(500), [0, 1]);
});

test("clocks and spans", () => {
  assert.equal(R.clockText(1367), "22:47");
  assert.equal(R.clockText(1367, false), "10:47");
  assert.equal(R.clockText(-1), "23:59");
  assert.equal(R.spanText(65430, true), "01:05.43");
  assert.equal(R.spanText(3725000), "1:02:05");
});

test("a plan may go over midnight", () => {
  assert.equal(R.within(30, 1320, 420), true);
  assert.equal(R.within(700, 1320, 420), false);
  assert.equal(R.within(700, 0, 0), false);
});

test("quiet by hand ends, quiet by plan belongs to the day it begins on", () => {
  const at = (day, hour, minute = 0) => new Date(2026, 11, day, hour, minute).getTime();
  const quiet = { on: false, until: 0, from: 1320, to: 420, days: 1 << 5 };
  assert.equal(R.isQuiet({ ...quiet, on: true, from: 0, to: 0 }, at(23, 12)), true);
  assert.equal(R.isQuiet({ ...quiet, on: true, until: at(23, 13), from: 0, to: 0 }, at(23, 12)), true);
  assert.equal(R.isQuiet({ ...quiet, on: true, until: at(23, 13), from: 0, to: 0 }, at(23, 13)), false);
  // The 25th is a Friday
  assert.equal(R.isQuiet(quiet, at(25, 23)), true);
  assert.equal(R.isQuiet(quiet, at(26, 6, 59)), true);
  assert.equal(R.isQuiet(quiet, at(26, 7)), false);
  assert.equal(R.isQuiet(quiet, at(25, 3)), false);
  assert.equal(R.isQuiet(quiet, at(26, 23)), false);
});

test("who still rings while it is quiet", () => {
  const who = { calls: 1, again: true };
  assert.equal(R.ringsThrough(who, { star: true }, false), true);
  assert.equal(R.ringsThrough(who, { star: false }, false), false);
  assert.equal(R.ringsThrough(who, null, true), true);
  assert.equal(R.ringsThrough({ calls: 1, again: false }, null, true), false);
  assert.equal(R.ringsThrough({ calls: 2 }, { star: false }, false), true);
  assert.equal(R.ringsThrough({ calls: 3 }, null, false), true);
  assert.equal(R.ringsThrough({ calls: 0, again: false }, { star: true }, false), false);
});

test("the hours of a forecast become the days of the one who looks", () => {
  const first = new Date(2026, 11, 24, 18).getTime() / 1000;
  const n = 40;
  const hours = R.hoursAhead({ first, names: ["A", "B"], sky: Array.from({ length: n }, (_, i) => (i >= 10 && i < 13 ? 2 : 1)), degrees: Array.from({ length: n }, (_, i) => i), rain: Array.from({ length: n }, (_, i) => (i === 11 ? 80 : 0)) }, (name) => (name === "A" ? "sun" : "rain"));
  assert.equal(hours.length, n);
  const days = R.daysAhead(hours, first * 1000, 7);
  assert.deepEqual(days.map((d) => [d.low, d.high, d.rain, d.sky]), [[0, 5, 0, "sun"], [6, 29, 80, "rain"]]);
});

test("an alarm rings at the next day it is set for", () => {
  const now = new Date(2026, 11, 23, 22, 47).getTime();
  assert.equal(R.nextRing({ at: 420, days: 0 }, now), new Date(2026, 11, 24, 7, 0).getTime());
  assert.equal(R.nextRing({ at: 1380, days: 0 }, now), new Date(2026, 11, 23, 23, 0).getTime());
  assert.equal(R.nextRing({ at: 420, days: 1 << 1 }, now), new Date(2026, 11, 28, 7, 0).getTime());
  assert.equal(R.nextRing({ at: 420, days: 1 << 3 }, now), new Date(2026, 11, 30, 7, 0).getTime());
});

test("the city clock rings when it goes over the time, not when it jumps", () => {
  assert.equal(R.passed(420, 419, 420), true);
  assert.equal(R.passed(420, 418, 423), true);
  assert.equal(R.passed(0, 1439, 0), true);
  assert.equal(R.passed(420, 420, 421), false);
  assert.equal(R.passed(420, null, 420), false);
  assert.equal(R.passed(420, 100, 700), false);
});

test("jobs open an app from their grade up", () => {
  assert.equal(R.jobOk(null, null), true);
  assert.equal(R.jobOk({ taxi: 1 }, { name: "taxi", grade: 0 }), false);
  assert.equal(R.jobOk({ taxi: 1 }, { name: "taxi", grade: 1 }), true);
});

const base = { dock: ["a", "b"], pages: [["c", "d"]], away: [], apps: [], gone: [], widgets: true };

test("every app is somewhere once and new ones come last", () => {
  assert.deepEqual(R.layout(base, ["a", "b", "c", "d", "new"]), { dock: ["a", "b"], pages: [["c", "d", "new"]] });
  assert.deepEqual(R.layout(base, ["a", "c"]), { dock: ["a"], pages: [["c"]] });
  assert.deepEqual(R.layout({ ...base, away: ["d"] }, ["a", "b", "c", "d"]), { dock: ["a", "b"], pages: [["c"]] });
  assert.deepEqual(R.layout({ ...base, pages: [["c", "c", "a"]] }, ["a", "c"]), { dock: ["a"], pages: [["c"]] });
  const many = Array.from({ length: 60 }, (_, i) => `x${i}`);
  const all = R.layout({ ...base, dock: [], pages: [many.slice(0, 20)] }, many);
  assert.deepEqual(all.pages.map((p) => p.length), [16, 20, 20, 4]);
  assert.equal(new Set(all.pages.flat()).size, 60);
});

test("moving an app", () => {
  const place = { dock: ["a"], pages: [["b", "c", "d"]] };
  assert.deepEqual(R.move(place, "d", 0, 0), { dock: ["a"], pages: [["d", "b", "c"]] });
  assert.deepEqual(R.move(place, "b", "dock", 1), { dock: ["a", "b"], pages: [["c", "d"]] });
  assert.deepEqual(R.move(place, "a", 1, 5), { dock: [], pages: [["b", "c", "d"], ["a"]] });
  const full = { dock: ["1", "2", "3", "4"], pages: [["b"]] };
  assert.equal(R.move(full, "b", "dock", 0), full);
});

test("a picture keeps its shape and never grows", () => {
  assert.deepEqual(R.fit(4000, 3000, 2048), { width: 2048, height: 1536 });
  assert.deepEqual(R.fit(300, 200, 2048), { width: 300, height: 200 });
  assert.deepEqual(R.fit(9000, 1, 2048), { width: 2048, height: 1 });
});

test("the day is coldest at 5 and warmest at 15", () => {
  assert.equal(R.warmth(20, 30, 300), 20);
  assert.equal(R.warmth(20, 30, 900), 30);
  assert.ok(Math.abs(R.warmth(20, 30, 299) - 20) < 0.01);
});

const type = (keys) => keys.reduce((parts, key) => R.press(parts, key), []);

test("the calculator", () => {
  assert.equal(R.reckon(type(["1", "2", "+", "3", "×", "4"])), 24);
  assert.equal(R.reckon(["0.1", "+", "0.2"]), 0.3);
  assert.equal(R.reckon(["5", "÷", "0"]), null);
  assert.equal(R.reckon(type(["2", "0", "0", "+", "1", "0", "%"])), 220);
  assert.equal(R.reckon(type(["5", "0", "%"])), 0.5);
  assert.equal(R.reckon(type(["9", "sign", "-", "1"])), -10);
  assert.deepEqual(type(["5", "+", "-"]), ["5", "-"]);
  assert.deepEqual(type(["0", "7", ".", "5", "."]), ["7.5"]);
  assert.deepEqual(type(["1", "2", "back", "back"]), []);
  assert.equal(R.reckon([]), 0);
  assert.equal(R.groupDigits("-1234567.891"), "-1,234,567.891");
});

test("contacts stand under each letter once", () => {
  const names = ["❤ Bob", "Anna", "Ben", "Émile", "Eva", "Erik", "!!", "เมย์", "แมว", "7up"];
  const groups = R.byLetter(names.map((name) => ({ name })), "en");
  const letters = groups.map((g) => g.letter);
  assert.equal(new Set(letters).size, letters.length);
  assert.deepEqual(groups.find((g) => g.letter === "B").people.map((p) => p.name), ["❤ Bob", "Ben"]);
  assert.deepEqual(groups.find((g) => g.letter === "ม").people.map((p) => p.name), ["เมย์", "แมว"]);
  assert.equal(letters.at(-1), "#");
  assert.ok(letters.indexOf("A") < letters.indexOf("B"));
});
