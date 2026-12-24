import assert from "node:assert/strict";
import { test } from "node:test";
import { afterwards, counted, feeOf, isFull, mostOf, payout, problem } from "../src/lib/rules.js";
import { digits, initial, rgb, shape, when } from "../src/lib/format.js";

test("the fee is the one of the server", () => {
  assert.equal(feeOf(false, 1000), 0);
  assert.equal(feeOf({ fee: { flat: 10, percent: 1.5 } }, 1000), 25);
  assert.equal(feeOf({ fee: { flat: 0, percent: 1 } }, 50), 1);
  assert.equal(feeOf({ fee: { flat: 0, percent: 1 } }, 49), 0);
  assert.equal(feeOf({ fee: { flat: 10, percent: 0 } }, 0), 0);
});

test("paying everybody adds up for all of them", () => {
  assert.deepEqual(payout(500, 6, 3000, 50000), { total: 3000, why: null });
  assert.equal(payout(500, 6, 2999, 50000).why, "no_money");
  assert.equal(payout(50001, 1, 1e9, 50000).why, "most");
  assert.equal(payout(500, 0, 3000, 50000).why, "empty");
  assert.equal(payout(0, 6, 3000, 50000).why, "empty");
  assert.equal(payout(500, 6, null, 50000).why, null);
});

test("accounts of others only count where the kind says in how many somebody can be", () => {
  const others = [{ kind: 4, role: "member" }, { kind: 4, role: "member" }];
  assert.equal(counted(others, 4), 0);
  assert.equal(isFull(others, { index: 4, most: 2 }), false);
  assert.equal(isFull(others, { index: 4, most: 2, room: 2 }), true);
  assert.equal(isFull([{ kind: 4, role: "owner" }, { kind: 4 }], { index: 4, most: 2 }), true);
  assert.equal(isFull([{ kind: 2, role: "job" }], { index: 2, most: 1 }), true);
  assert.equal(isFull([{ kind: 3, role: "partner" }], { index: 3, most: 0, room: 1 }), true);
  assert.equal(isFull([{ kind: 3, role: "partner" }], { index: 3, most: 1 }), false);
  assert.equal(isFull([], undefined), false);
});

test("all is as much as still leaves room for the fee", () => {
  assert.equal(mostOf(true, 5000, 1e9), 5000);
  assert.equal(mostOf({ most: 3000 }, 5000, 1e9), 3000);
  assert.equal(mostOf(true, 0, 1e9), 0);
  for (const fee of [{ flat: 10, percent: 0 }, { flat: 0, percent: 1 }, { flat: 7, percent: 2.5 }, { flat: 0, percent: 100 }]) {
    for (const have of [1, 5, 9, 10, 11, 12, 101, 999, 5000, 123457]) {
      const most = mostOf({ fee }, have, 1e9);
      assert.ok(most === 0 || most + feeOf({ fee }, most) <= have);
      assert.ok(most + 1 + feeOf({ fee }, most + 1) > have, `${JSON.stringify(fee)} ${have} ${most}`);
    }
  }
});

test("what is wrong with an amount", () => {
  const rule = { least: 100, most: 1000, fee: { flat: 5, percent: 0 } };
  assert.equal(problem("withdraw", rule, 0, 500, 1e9), "empty");
  assert.equal(problem("withdraw", rule, 50, 500, 1e9), "least");
  assert.equal(problem("withdraw", rule, 1001, 5000, 1e9), "most");
  assert.equal(problem("withdraw", rule, 500, 504, 1e9), "no_money");
  assert.equal(problem("deposit", rule, 500, 504, 1e9), "no_cash");
  assert.equal(problem("withdraw", rule, 500, 505, 1e9), null);
  assert.equal(problem("withdraw", {}, 2e9, 5e9, 1e9), "most");
});

test("the balance afterwards", () => {
  assert.equal(afterwards("deposit", 100, 50, 5), 150);
  assert.equal(afterwards("withdraw", 100, 50, 5), 45);
  assert.equal(afterwards("transfer", 100, 50, 0), 50);
});

test("numbers while they are typed", () => {
  assert.equal(digits("0012,500"), "12500");
  assert.equal(digits("-5"), "5");
  assert.equal(digits("abc"), "");
  assert.equal(shape("1001234567", "###-#-#####-#"), "100-1-23456-7");
  assert.equal(shape("1001", "###-#-#####-#"), "100-1");
  assert.equal(shape("100", "###-#-#####-#"), "100");
  assert.equal(shape("100-1-2", "###-#-#####-#"), "100-1-2");
});

test("dates", () => {
  const now = new Date(2026, 11, 24, 9, 0).getTime() / 1000;
  const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  const at = (...args) => new Date(...args).getTime() / 1000;
  assert.deepEqual(when(at(2026, 11, 24, 8, 5), now, months, { today: "Today" }), { day: "Today", time: "08:05", today: true });
  assert.equal(when(at(2026, 11, 23, 23, 59), now, months, { yesterday: "Yesterday" }).day, "Yesterday");
  assert.equal(when(at(2026, 10, 2, 23, 59), now, months).day, "2 Nov");
});

test("letters and colors", () => {
  assert.equal(initial("sara B."), "S");
  assert.equal(initial("เมย์"), "ม");
  assert.equal(initial(""), "");
  assert.equal(rgb("#0aaffb"), "10, 175, 251");
  assert.equal(rgb("#fff"), "255, 255, 255");
  assert.equal(rgb("red"), "10, 175, 251");
});
