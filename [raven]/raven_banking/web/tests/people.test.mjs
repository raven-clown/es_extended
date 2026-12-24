import assert from "node:assert/strict";
import { test } from "node:test";
import { limitWrong, mayGive, nameOf, setOf, startOf } from "../src/lib/people.js";

const SEE = 1, HISTORY = 2, DEPOSIT = 4, WITHDRAW = 8, TRANSFER = 16, PEOPLE = 32, SETTINGS = 64, ALL = 127;
const rights = {
  list: [{ name: "see", label: "See", bit: SEE }, { name: "deposit", label: "Deposit", bit: DEPOSIT }],
  sets: [{ name: "spend", label: "Spends", rights: SEE | HISTORY | DEPOSIT | WITHDRAW | TRANSFER }, { name: "view", label: "Looks", rights: SEE | HISTORY }],
  out: WITHDRAW | TRANSFER,
  people: PEOPLE,
};

test("only the owner can give the right people, and nobody more than they have", () => {
  assert.equal(mayGive({ role: "owner", rights: ALL }, rights), ALL);
  assert.equal(mayGive({ role: "member", rights: PEOPLE | SEE }, rights), SEE);
  assert.equal(mayGive({ role: "job", job: true, rights: ALL }, rights, SEE | DEPOSIT | PEOPLE), SEE | DEPOSIT);
  assert.equal(mayGive({ role: "job", job: true, rights: ALL }, rights, 0), 0);
  assert.equal(mayGive({ role: "owner", rights: ALL }, rights, 0), ALL);
});

test("a limit can not be above the own one, and none is above every limit", () => {
  const account = { once: 1000, day: 5000 };
  assert.equal(limitWrong(account, rights, WITHDRAW, 1000, 5000), false);
  assert.equal(limitWrong(account, rights, WITHDRAW, 1001, 5000), true);
  assert.equal(limitWrong(account, rights, TRANSFER, 1000, 0), true);
  assert.equal(limitWrong(account, rights, SEE, 0, 0), false);
  assert.equal(limitWrong({}, rights, WITHDRAW, 0, 0), false);
});

test("a new member starts with what the kind says, as far as it can be given", () => {
  const start = SEE | DEPOSIT | WITHDRAW;
  assert.deepEqual(startOf({ role: "owner", rights: ALL, start }, rights), { rights: start, once: 0, day: 0 });
  assert.deepEqual(startOf({ role: "member", rights: SEE | WITHDRAW | PEOPLE, start, once: 100, day: 300 }, rights), { rights: SEE | WITHDRAW, once: 100, day: 300 });
  assert.deepEqual(startOf({ role: "member", rights: SEE | PEOPLE, start, once: 100 }, rights), { rights: SEE, once: 0, day: 0 });
});

test("rights have the name of their set, or of the only one, or are their own", () => {
  const words = { none: "None", own: "Custom" };
  assert.equal(setOf(SEE | HISTORY, rights.sets).name, "view");
  assert.equal(setOf(SEE, rights.sets), null);
  assert.equal(nameOf(SEE | HISTORY, rights, words), "Looks");
  assert.equal(nameOf(DEPOSIT, rights, words), "Deposit");
  assert.equal(nameOf(SEE | SETTINGS | DEPOSIT, rights, words), "Custom");
  assert.equal(nameOf(0, rights, words), "None");
});
