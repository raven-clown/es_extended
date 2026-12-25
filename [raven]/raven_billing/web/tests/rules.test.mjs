import test from "node:test";
import assert from "node:assert/strict";
import { addSlip, arranged, debt, draft, merge, owed, payable, payment, sorted, sources, titleOf } from "../src/lib/rules.js";
import { countdown, digits, fill, num, when } from "../src/lib/format.js";

const bill = (id, state = "open", left = 100, rest = {}) => ({ id, state, left, amount: 500, paid: 0, held: 0, lines: [], ...rest });
const ids = (list) => list.map((row) => row.id);

test("what is owed leaves out what was paid and what is on its way", () => {
  assert.equal(owed(bill(1, "open", 0, { paid: 100, held: 150 })), 250);
  assert.equal(owed(bill(1, "open", 0, { paid: 500, held: 100 })), 0);
  assert.equal(payable(bill(1, "asked")), false);
  assert.equal(debt([bill(1), bill(2, "asked"), bill(3, "cancelling"), bill(4, "open", 0, { paid: 200 })]), 800);
});

test("questions first, then what is taken next", () => {
  assert.deepEqual(ids(sorted([bill(1, "open", 90), bill(2, "cancelling"), bill(3, "open", 5), bill(4, "asked"), bill(5, "open", 5)])), [4, 5, 3, 1, 2]);
});

test("a bill keeps its place while the window is open", () => {
  const first = ids(arranged([], [bill(1, "open", 50), bill(2, "asked"), bill(3, "open", 10)]));
  assert.deepEqual(first, [2, 3, 1]);
  assert.deepEqual(ids(arranged(first, [bill(1, "open", 50), bill(2, "open", 1800), bill(3, "open", 10)])), [2, 3, 1]);
  assert.deepEqual(ids(arranged(first, [bill(1), bill(2, "open", 1800), bill(8, "open", 1), bill(9, "asked")])), [9, 2, 1, 8]);
});

test("the title comes from the lines, without any from the sender", () => {
  assert.equal(titleOf({ sender: "Police", lines: [{ label: "Speeding" }, { label: "Red light" }] }), "Speeding, Red light");
  assert.equal(titleOf({ sender: "Police", lines: [] }), "Police");
});

test("older rows join without doubles", () => {
  assert.deepEqual(ids(merge([bill(9), bill(7)], [bill(7), bill(5)])), [9, 7, 5]);
});

test("sources follow the order of the server", () => {
  const names = { cash: "Cash", bank: "Bank", any: (a, b) => `${a}, then ${b}` };
  const have = { cash: 10, bank: 20, accounts: [{ number: "1101", name: "Boat", balance: 5 }] };
  assert.deepEqual(sources({ ...have, order: ["bank", "money"] }, names)[0], { from: null, name: "Bank, then Cash", have: 30 });
  assert.deepEqual(sources({ ...have, order: ["bank"] }, names).map((place) => place.from), ["cash", "bank", "1101"]);
});

test("a payment is never more than the debt or what is there", () => {
  assert.deepEqual(payment({ need: 500, have: 900, typed: null, part: true }), { amount: 500, why: null });
  assert.deepEqual(payment({ need: 500, have: 300, typed: null, part: true }), { amount: 300, why: null });
  assert.equal(payment({ need: 500, have: 300, typed: null, part: false }).why, "poor");
  assert.equal(payment({ need: 500, have: 900, typed: 501, part: true }).why, "over");
  assert.equal(payment({ need: 500, have: 300, typed: 301, part: true }).why, "poor");
  assert.equal(payment({ need: 500, have: 300, typed: 0, part: true }).why, "empty");
  assert.equal(payment({ need: 0, have: 300, typed: null, part: true }).why, "gone");
});

test("a draft knows its lines, its range and the limit of the rank", () => {
  const page = { templates: [{ index: 1, min: 100, max: 500 }, { index: 2, min: 300, max: 300 }], lines: 2, rankMost: 700, most: 1e8 };
  const none = { on: false, text: "", amount: 0 };
  assert.equal(draft(page, {}, none).why, "none");
  assert.deepEqual(draft(page, { 1: 200, 2: 300 }, none).lines, [{ index: 1, amount: 200 }, { index: 2, amount: 300 }]);
  assert.equal(draft(page, { 1: 200, 2: 300 }, none).full, true);
  assert.equal(draft(page, { 1: 50 }, none).why, "range");
  assert.equal(draft(page, { 1: 450, 2: 300 }, none).why, "rank");
  assert.equal(draft({ ...page, rankMost: 0 }, { 1: 450, 2: 300 }, none).why, null);
  assert.equal(draft(page, {}, { on: true, text: "  ", amount: 5 }).why, "range");
  assert.deepEqual(draft(page, {}, { on: true, text: " Door ", amount: 5 }).lines, [{ index: 0, amount: 5, text: "Door" }]);
});

test("a second slip adds up what was taken and shows the newest rest", () => {
  const first = addSlip(null, { money: 5, bank: 10, other: 0, owed: 100, left: 20 });
  assert.deepEqual(addSlip(first, { money: 1, bank: 2, other: 3, owed: 0, left: 9 }), { money: 6, bank: 12, other: 3, owed: 0, left: 9 });
});

test("numbers, words and time", () => {
  assert.equal(num(1234567), "1,234,567");
  assert.equal(digits("$1,2a3"), "123");
  assert.equal(fill("%s of %s", 1, "2"), "1 of 2");
  assert.equal(countdown(65, "%s d %s h"), "1:05");
  assert.equal(countdown(3 * 86400 + 7200, "%s d %s h"), "3 d 2 h");
  const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  const now = new Date(2026, 11, 24, 12, 0).getTime() / 1000;
  const names = { today: "Today", yesterday: "Yesterday" };
  assert.match(when(now - 3600, now, months, names), /^Today/);
  assert.match(when(now - 86400, now, months, names), /^Yesterday/);
  assert.match(when(now - 5 * 86400, now, months, names), /19 Dec/);
});
