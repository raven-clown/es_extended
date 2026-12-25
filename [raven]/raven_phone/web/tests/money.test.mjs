import assert from "node:assert/strict";
import { test } from "node:test";
import { amountText, band, byDay, mergeRows, rosette, shape, targetsOf, typeAmount, shareOf } from "../src/lib/money.js";

test("amounts and numbers are written the way the bank does", () => {
  assert.equal(amountText(-1250000), "1,250,000");
  assert.equal(amountText("x"), "0");
  assert.equal(shape("1004827153", "###-#-#####-#"), "100-4-82715-3");
  assert.equal(shape("55", "###-#-#####-#"), "55");
  assert.equal(shape("55", ""), "55");
});

test("an amount starts without zeros and ends at ten digits", () => {
  const type = (keys) => keys.reduce(typeAmount, "");
  assert.equal(type(["0", "000", "5", "000"]), "5000");
  assert.equal(type(["1", "2", "back"]), "1");
  assert.equal(type(["back"]), "");
  assert.equal(type(Array(20).fill("9")).length, 10);
});

test("digits are offered as what they can be", () => {
  const of = (digits, phones = true) => targetsOf(digits, "08########", "###-#-#####-#", phones);
  assert.deepEqual(of("0812345678"), ["phone"]);
  assert.deepEqual(of("1004827153"), ["account"]);
  assert.deepEqual(of("0812345678", false), []);
  assert.deepEqual(of("10"), []);
  assert.deepEqual(targetsOf("1234567890", "##########", "###-#-#####-#", true), ["phone", "account"]);
});

test("a new first page joins the rows below it and never leaves a hole", () => {
  const rows = (...ids) => ids.map((id) => ({ id }));
  const ids = (list) => list.map((r) => r.id);
  assert.deepEqual(ids(mergeRows(rows(9, 8, 7), rows(8, 7, 6, 5))), [9, 8, 7, 6, 5]);
  assert.deepEqual(ids(mergeRows(rows(9, 8, 7), rows(5, 4))), [9, 8, 7]);
  assert.deepEqual(ids(mergeRows([], rows(5, 4))), []);
});

test("rows are put together by day", () => {
  const at = (day, hour) => new Date(2026, 0, day, hour).getTime() / 1000;
  assert.deepEqual(byDay([{ at: at(3, 9) }, { at: at(3, 1) }, { at: at(1, 5) }]).map((d) => d.rows.length), [2, 1]);
});

test("each account has its own engraving, the same every time", () => {
  assert.equal(band("1004827153", 408, 206), band("1004827153", 408, 206));
  assert.notEqual(band("1004827153", 408, 206), band("1107730942", 408, 206));
  assert.ok(!/NaN|Infinity/.test(band("1", 408, 206) + rosette("1", 44)));
});

test("a shared total is rounded up", () => {
  assert.equal(shareOf(1000, 3), 334);
  assert.equal(shareOf(900, 3), 300);
  assert.equal(shareOf(900, 0), 0);
});
