import { test } from "node:test";
import assert from "node:assert/strict";
import * as P from "../src/lib/plan.js";

const utc = (...v) => Date.UTC(...v) / 1000;

test("the 31st is the last day of a shorter month", () => {
  const plan = { at: utc(2026, 0, 31, 20), again: P.MONTHLY, zone: 0 };
  assert.deepEqual(P.times(plan, utc(2026, 0, 1), utc(2026, 4, 1)), [utc(2026, 0, 31, 20), utc(2026, 1, 28, 20), utc(2026, 2, 31, 20), utc(2026, 3, 30, 20)]);
  assert.equal(P.timeAt({ at: utc(2028, 1, 29), again: P.YEARLY, zone: 0 }, 1), utc(2029, 1, 28));
});

test("months are counted where the appointment was made", () => {
  // Half past midnight on the 1st in Bangkok is still the 31st in London
  const plan = { at: utc(2026, 0, 31, 17, 30), again: P.MONTHLY, zone: 420 };
  assert.equal(P.timeAt(plan, 1), utc(2026, 1, 28, 17, 30));
  assert.equal(P.timeAt(plan, 2), utc(2026, 2, 31, 17, 30));
});

test("one that comes again is found years later", () => {
  const plan = { at: utc(2026, 0, 1, 8), again: P.DAILY, zone: 0 };
  assert.deepEqual(P.times(plan, utc(2031, 5, 1), utc(2031, 5, 3)), [utc(2031, 5, 1, 8), utc(2031, 5, 2, 8)]);
  assert.equal(P.nextTime({ ...plan, again: P.WEEKLY }, utc(2026, 0, 2)), utc(2026, 0, 8, 8));
  assert.equal(P.nextTime({ ...plan, again: P.MONTHLY }, utc(2035, 6, 1, 9)), utc(2035, 7, 1, 8));
  assert.equal(P.nextTime({ ...plan, again: P.ONCE }, utc(2026, 0, 2)), null);
});

test("a month begins with a Monday and holds whole weeks", () => {
  const days = P.monthDays(2026, 11);
  assert.equal(days.length, 35);
  assert.equal(days[0].date.getDay(), 1);
  assert.deepEqual([days[0].out, days[1].out, days[34].out], [true, false, true]);
  const one = { id: 1, at: new Date(2026, 11, 24, 20).getTime() / 1000, again: 0, zone: 0 };
  const two = { ...one, id: 2, at: one.at - 3600 };
  const map = P.byDay([one, two], days[0].date / 1000, days[34].date / 1000);
  assert.deepEqual(map.get(P.dayKey(new Date(2026, 11, 24))).map((v) => v.plan.id), [2, 1]);
  assert.deepEqual(P.coming([one, two], two.at + 1, 3).map((v) => v.plan.id), [1]);
});
