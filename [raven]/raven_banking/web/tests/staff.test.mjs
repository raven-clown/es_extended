import assert from "node:assert/strict";
import { test } from "node:test";
import { controls, fresh } from "../src/lib/staff.js";

const FROZEN = { number: 1, person: "Omar", frozen: "Tax" };
const SARA = { number: 2, person: "Sara" };
const KIM = { number: 3, person: "Kim" };

const pause = (ms = 0) => new Promise((done) => setTimeout(done, ms));

function desk(replies = {}) {
  const sent = [];
  const admin = fresh();
  const call = (name, body) => {
    let give;
    const answer = new Promise((done) => (give = done));
    const row = { name, body, give };
    sent.push(row);
    const reply = replies[name];
    if (reply) give(typeof reply === "function" ? reply(body) : reply);
    return answer;
  };
  return { admin, sent, asked: (name) => sent.filter((row) => row.name === name), ...controls(admin, call, { typing: 5, resting: 15 }) };
}

const looks = ({ number }) => ({ ok: true, account: { number }, rows: [{ id: 9 }], more: true });

test("holding an arrow key moves the mark and asks once, for where it rests", async () => {
  const d = desk({ adminLook: looks });
  d.admin.rows = [FROZEN, SARA, KIM];
  for (let i = 0; i < 30; i += 1) d.aim([1, 2, 3][i % 3]);
  assert.equal(d.admin.chosen, 3);
  assert.equal(d.asked("adminLook").length, 0);
  await pause(40);
  assert.deepEqual(d.asked("adminLook").map((row) => row.body.number), [3]);
  assert.equal(d.admin.record.account.number, 3);
});

test("enter opens what was typed, not what is still in the list", async () => {
  const d = desk({ adminLook: looks });
  const opened = d.begin();
  d.sent[0].give({ ok: true, rows: [FROZEN] });
  await opened;
  d.type("sara");
  const pressed = d.enter();
  await pause();
  assert.equal(d.asked("adminLook").length, 0);
  assert.equal(d.sent[1].body.text, "sara");
  d.sent[1].give({ ok: true, rows: [SARA, KIM] });
  await pressed;
  assert.deepEqual(d.asked("adminLook").map((row) => row.body.number), [2]);
  await pause(20);
  assert.equal(d.asked("adminFind").length, 2, "the wait for more letters is over");
});

test("enter opens nothing when the search failed", async () => {
  const d = desk({ adminFind: { ok: false, text: "No database" }, adminLook: looks });
  d.admin.rows = [FROZEN];
  d.admin.text = "sara";
  await d.enter();
  assert.equal(d.asked("adminLook").length, 0);
  assert.equal(d.admin.error, "No database");
});

test("a search that failed does not say that nothing is there", async () => {
  const d = desk({ adminFind: { ok: false, text: "No database" } });
  await d.begin();
  assert.equal(d.admin.ready, false);
  assert.equal(d.admin.shown, null);
});

test("one search runs at a time, and only the newest text comes after it", async () => {
  const d = desk();
  d.begin();
  for (const text of ["s", "sa", "sara"]) {
    d.admin.text = text;
    d.find();
  }
  assert.equal(d.sent.length, 1);
  d.sent[0].give({ ok: true, rows: [FROZEN] });
  await pause();
  assert.deepEqual(d.sent.map((row) => row.body.text), ["", "sara"]);
  assert.deepEqual(d.admin.rows, [], "the answer of the old one is not shown");
  d.sent[1].give({ ok: true, rows: [SARA] });
  await pause();
  assert.deepEqual([d.admin.rows, d.admin.shown], [[SARA], "sara"]);
});

test("a late answer about another account is thrown away, going back asks nothing", async () => {
  const d = desk();
  d.choose(2);
  d.choose(3);
  d.sent[1].give(looks({ number: 3 }));
  await pause();
  d.sent[0].give(looks({ number: 2 }));
  await pause();
  assert.equal(d.admin.record.account.number, 3);
  d.choose(2);
  d.choose(3);
  assert.deepEqual([d.sent.length, d.admin.looking, d.admin.chosen], [3, false, 3]);
  d.sent[2].give(looks({ number: 2 }));
  await pause();
  assert.equal(d.admin.record.account.number, 3);
});

test("an account that can not be read leaves the one that is open", async () => {
  const d = desk();
  d.choose(2);
  d.sent[0].give(looks({ number: 2 }));
  await pause();
  d.choose(3);
  d.sent[1].give({ ok: false, text: "No database" });
  await pause();
  assert.deepEqual([d.admin.chosen, d.admin.record.account.number, d.admin.line.text], [2, 2, "No database"]);
  d.choose(3);
  assert.equal(d.sent.length, 3, "it can be tried again");
});

test("a page of the history that failed can be asked for again", async () => {
  let works = false;
  const d = desk({ adminLook: looks, adminHistory: () => (works ? { ok: true, rows: [{ id: 8 }], more: false } : { ok: false, text: "No database" }) });
  await d.choose(2);
  await d.older();
  assert.deepEqual([d.admin.record.book.more, d.admin.line.text], [true, "No database"]);
  works = true;
  await d.older();
  assert.deepEqual([d.admin.record.book.rows.map((row) => row.id), d.admin.record.book.more, d.admin.line], [[9, 8], false, null]);
});

test("frozen without the account read again is still shown as frozen", async () => {
  const d = desk({ adminLook: looks, adminFreeze: { ok: true } });
  d.admin.rows = [{ ...SARA }];
  await d.choose(2);
  d.admin.record.events.rows = [{ id: 1 }];
  assert.equal(await d.freeze("Tax"), null);
  assert.equal(d.admin.record.account.frozen, "Tax");
  assert.equal(d.admin.rows[0].frozen, "Tax");
  assert.equal(d.admin.record.events.rows.length, 1);
  await d.freeze();
  assert.equal(d.admin.record.account.frozen, undefined);
});

test("opening the window again starts from nothing", async () => {
  const d = desk({ adminFind: { ok: true, rows: [SARA] }, adminLook: looks });
  await d.begin();
  await d.choose(2);
  d.type("omar");
  d.aim(3);
  await d.begin();
  await pause(30);
  assert.deepEqual([d.admin.text, d.admin.record, d.admin.chosen], ["", null, null]);
  assert.equal(d.asked("adminLook").length, 1);
});
