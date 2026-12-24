import { test } from "node:test";
import assert from "node:assert/strict";
import { barsOf, daysOf, scaleOf, short } from "../src/lib/graph.js";

test("the balance of each day is counted back from today", () => {
  const rows = daysOf({ count: 4, today: 1000000, days: [1, 500, 0, 3, 100, 250] }, 1000);
  assert.deepEqual(rows.map((row) => row.balance), [650, 1150, 1150, 1000]);
  assert.deepEqual(rows.map((row) => row.into), [0, 500, 0, 100]);
  assert.equal(rows[3].at, (1000000 + 43200) * 1000);
  assert.equal(rows[0].at, (1000000 - 3 * 86400 + 43200) * 1000);
});

test("a balance that moved after the days were read changes only today", () => {
  const rows = daysOf({ count: 3, today: 1000000, balance: 1000, days: [2, 100, 0] }, 51000);
  assert.deepEqual(rows.map((row) => row.balance), [900, 900, 51000]);
});

test("no graph without days, and nothing breaks with odd ones", () => {
  assert.deepEqual(daysOf(undefined, 5), []);
  assert.deepEqual(daysOf({ count: 0 }, 5), []);
  assert.equal(daysOf({ count: 2, days: {} }, 5)[0].balance, 5);
  assert.equal(daysOf({ count: 1, days: [9, 1, 1] }, 5).length, 1);
});

test("the scale starts at zero and ends above the highest", () => {
  assert.deepEqual(scaleOf([0, 0]), { to: 1, ticks: [0] });
  assert.deepEqual(scaleOf([84250, 60000]).ticks, [0, 50000, 100000]);
  for (const n of [1, 3, 7, 999, 1234567, 1e12]) {
    const { to, ticks } = scaleOf([n]);
    assert.ok(to >= n && ticks.length >= 2 && ticks.length <= 5, String(n));
  }
});

test("bars share one scale, and a small amount can still be seen", () => {
  const bars = barsOf([{ into: 1000, out: 500 }, { into: 0, out: 1 }]);
  assert.deepEqual(bars, [{ into: 1, out: 0.5 }, { into: 0, out: 0.03 }]);
  assert.deepEqual(barsOf([{ into: 0, out: 0 }]), [{ into: 0, out: 0 }]);
  assert.deepEqual(barsOf([]), []);
});

test("short numbers", () => {
  assert.deepEqual([0, 950, 1500, 100000, 2500000, 1e9].map(short), ["0", "950", "1.5K", "100K", "2.5M", "1B"]);
});
