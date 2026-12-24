import assert from "node:assert/strict";
import { test } from "node:test";
import { isMoving, isOver, isPayable, isSoon, partOf, readCard, readDue, renew, sumOf, timeLeft } from "../src/lib/due.js";
import { DUE, readBody } from "../src/lib/talk.js";

const raw = [4, "fine", "open", 500, 400, 600, 1000, false, "Police", "Sam", [["Speeding", 500], ["Red light", false]], false];

test("a bill from the server counts its time from now", () => {
  const bill = readDue(raw, 5000);
  assert.equal(bill.until, 605000);
  assert.deepEqual([bill.id, bill.owed, bill.label, bill.note, bill.closed], [4, 400, "Police", null, null]);
  assert.deepEqual(bill.reasons, [{ label: "Speeding", amount: 500 }, { label: "Red light", amount: null }]);
  assert.equal(readDue([4, "fine", "paid", 5, 0, false, 1, 2, false, false, {}, false], 0).until, null);
});

test("the time left has days, hours and minutes and ends", () => {
  assert.deepEqual(timeLeft(90061000, 0), { days: 1, hours: 1, minutes: 2 });
  assert.deepEqual(timeLeft(1000, 0), { days: 0, hours: 0, minutes: 1 });
  assert.equal(timeLeft(1000, 1000), null);
});

test("only an open bill with little time warns", () => {
  assert.equal(isSoon({ state: "open", owed: 5, until: 60000 }, 0), true);
  assert.equal(isSoon({ state: "open", until: 6000000 }, 0), false);
  assert.equal(isSoon({ state: "open", until: null }, 0), false);
  assert.equal(isSoon({ state: "asked", until: 60000 }, 0), false);
});

test("what waits for an answer is not owed yet", () => {
  assert.equal(sumOf([{ state: "open", owed: 5 }, { state: "asked", owed: 7 }, { state: "open", owed: 1 }]), 6);
  assert.deepEqual(["open", "asked", "paid", "cancelling"].map((state) => isOver({ state })), [false, false, true, true]);
});

test("a bill the bank still works on is open with nothing to pay", () => {
  const moving = { state: "open", owed: 0, until: 60000 };
  assert.deepEqual([isMoving(moving), isPayable(moving), isSoon(moving, 0)], [true, false, false]);
  assert.deepEqual([isMoving({ state: "asked", owed: 0 }), isPayable({ state: "open", owed: 5 }), isMoving({ state: "paid", owed: 0 })], [false, true, false]);
});

test("a part is never more than what is open", () => {
  assert.deepEqual(partOf("600", 500), { amount: 600, over: true });
  assert.deepEqual(partOf("", 500), { amount: 0, over: false });
});

test("a bill that is read again stays the same one", () => {
  const old = [readDue(raw, 0)];
  const [same, other] = renew(old, [{ ...readDue(raw, 0), owed: 9 }, { id: 5 }]);
  assert.equal(same, old[0]);
  assert.equal(old[0].owed, 9);
  assert.equal(other.id, 5);
});

test("a bill in a chat says who paid it", () => {
  const card = readCard([88, "open", 500, 300, "Police", false, 2, [[2, 150], [0, 50]], false]);
  assert.deepEqual(card.payers, [{ uid: 2, amount: 150 }, { uid: 0, amount: 50 }]);
  assert.deepEqual([card.first, card.count, card.note], [null, 2, null]);
  assert.deepEqual(readCard([88, "open", 5, 5, false, false, 0, {}, false]).payers, []);
  assert.deepEqual(readBody(DUE, "12 500 City Police"), { id: 12, amount: 500, label: "City Police" });
  assert.deepEqual(readBody(DUE, "12 500 "), { id: 12, amount: 500, label: "" });
});
