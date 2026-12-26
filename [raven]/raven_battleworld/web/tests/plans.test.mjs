import assert from "node:assert/strict";
import { test } from "node:test";
import { between, byDay, dayText, hhmm, leftText, minuteOf, over, shift, soon, step } from "../src/lib/plans.js";

const L = { today: "today", tomorrow: "Tomorrow", weekdays: "Sun Mon Tue Wed Thu Fri Sat", months: "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", in_minutes: "in %d min", in_hours: "in %d h %d min" };

test("days go over months and years", () => {
  assert.deepEqual([shift(20261231, 1), shift(20270101, -1), shift(20280228, 1), between(20261225, 20270102)], [20270101, 20261231, 20280229, 8]);
  assert.deepEqual([dayText(20261225, 20261225, L), dayText(20261226, 20261225, L), dayText(20261227, 20261225, L)], ["Today", "Tomorrow", "Sun 27 Dec"]);
});

test("how long it still takes", () => {
  assert.deepEqual([leftText(2880, L), leftText(5580, L), leftText(3, L), leftText(3600, L)], ["in 48 min", "in 1 h 33 min", "in 1 min", "in 1 h 0 min"]);
});

test("rows of a day stand together", () => {
  assert.deepEqual(byDay([{ day: 1 }, { day: 1 }, { day: 2 }]).map((part) => part.rows.length), [2, 1]);
  assert.deepEqual(byDay([]), []);
});

test("a typed time", () => {
  assert.deepEqual(["9", "930", "9:30", "21.30", "2130", " 00:05 "].map(minuteOf), [540, 570, 570, 1290, 1290, 5]);
  assert.deepEqual(["24", "9:75", "", "x", "12345", "9:3"].map(minuteOf), [null, null, null, null, null, null]);
  assert.equal(hhmm(5), "00:05");
});

test("the time a new one starts with, and the steps from there", () => {
  assert.deepEqual(soon(20261225, 720), { day: 20261225, minute: 750, note: "" });
  assert.deepEqual(soon(20261231, 1410), { day: 20270101, minute: 0, note: "" });
  assert.deepEqual([step({ day: 20261225, minute: 1430 }, 1), step({ day: 20261226, minute: 0 }, -1), step({ day: 20261225, minute: 725 }, -1)], [{ day: 20261226, minute: 0 }, { day: 20261225, minute: 1425 }, { day: 20261225, minute: 720 }]);
  assert.deepEqual([over({ day: 20261225, minute: 720 }, 20261225, 720), over({ day: 20261225, minute: 721 }, 20261225, 720), over({ day: 20261224, minute: 900 }, 20261225, 720)], [true, false, true]);
});
