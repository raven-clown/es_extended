import assert from "node:assert/strict";
import { test } from "node:test";
import { clock, hide } from "../src/lib/format.js";
import { sides } from "../src/lib/slip.js";

const own = { name: "Main account", text: "100-4-82031-7", color: "#0aaffb" };

test("a slip only shows the end of a number", () => {
  assert.equal(hide("100-4-82031-7"), "xxx-x-x2031-7");
  assert.equal(hide("1234"), "1234");
  assert.equal(hide(""), "");
});

test("money out goes from the own account, money in comes to it", () => {
  const row = { kind: "transfer", amount: -400, person: "May K.", other: "100-9-03321-8", label: "Transfer" };
  assert.deepEqual(sides(row, own, "Cash"), { from: own, to: { name: "May K.", text: "100-9-03321-8" } });
  assert.deepEqual(sides({ ...row, amount: 400 }, own, "Cash").to, own);
});

test("cash and scripts have no account on the other side", () => {
  assert.deepEqual(sides({ kind: "deposit", amount: 50 }, own, "Cash").from, { name: "Cash", text: "" });
  assert.deepEqual(sides({ kind: "withdraw", amount: -50 }, own, "Cash").to, { name: "Cash", text: "" });
  assert.deepEqual(sides({ kind: "script", amount: -50, label: "Payment" }, own, "Cash").to, { name: "Payment", text: "" });
});

test("the clock has two digits", () => {
  assert.equal(clock(new Date(2026, 0, 1, 7, 5)), "07:05");
});
