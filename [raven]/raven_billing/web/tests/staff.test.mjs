import test from "node:test";
import assert from "node:assert/strict";
import { controls, fresh } from "../src/lib/staff.js";

const bill = (id, rest = {}) => ({ id, state: "open", amount: 500, paid: 0, held: 0, lines: [], ...rest });
const person = (identifier) => ({ identifier, name: identifier.toUpperCase(), id: 1 });

function setup(answers) {
  const admin = fresh();
  const asked = [];
  const call = (name, body) => {
    asked.push([name, body]);
    return Promise.resolve(answers[name](body));
  };
  return { admin, asked, ...controls(admin, call, { typing: 0, resting: 0 }) };
}

const looks = { staffLook: ({ identifier }) => ({ ok: true, person: person(identifier), bills: [bill(7)], over: [bill(3, { state: "paid" })], more: true }) };

test("a bill that was looked for is chosen with its owner", async () => {
  const s = setup({ ...looks, staffFind: () => ({ ok: true, rows: [{ identifier: "sara", bill: 3, count: 0, owed: 0 }] }) });
  s.admin.text = "3";
  await s.enter();
  assert.deepEqual([s.admin.record.person.identifier, s.admin.bill, s.admin.view], ["sara", 3, "over"]);
  assert.deepEqual([s.admin.rows[0].count, s.admin.rows[0].owed], [1, 500]);
});

test("only the last person that was chosen shows up", async () => {
  const late = {};
  const s = setup({ staffLook: ({ identifier }) => new Promise((done) => (late[identifier] = () => done(looks.staffLook({ identifier })))) });
  const first = s.choose("sara");
  const second = s.choose("omar");
  late.omar();
  await second;
  late.sara();
  await first;
  assert.equal(s.admin.record.person.identifier, "omar");
});

test("leaving while somebody is looked up keeps the window as it is", async () => {
  let done;
  const s = setup({ staffLook: () => new Promise((yes) => (done = yes)) });
  const look = s.choose("sara");
  s.leave();
  done(looks.staffLook({ identifier: "sara" }));
  await look;
  assert.deepEqual([s.admin.record, s.admin.chosen, s.admin.looking], [null, null, false]);
});

test("a change shows the person as they are now and keeps the pages that were read", async () => {
  const s = setup({
    ...looks,
    staffOlder: () => ({ ok: true, rows: [bill(2, { state: "paid" }), bill(1, { state: "paid" })], more: false }),
    staffCancel: () => ({ ok: true, value: 0, person: person("sara"), bills: [], over: [bill(7, { state: "cancelled" }), bill(3, { state: "paid" })], more: true }),
  });
  await s.choose("sara");
  s.admin.bill = 7;
  await s.older();
  await s.run("staffCancel", { id: 7 });
  assert.deepEqual(s.admin.record.over.map((row) => row.id), [7, 3, 2, 1]);
  assert.deepEqual([s.admin.record.more, s.admin.record.open.length, s.admin.bill, s.admin.busy], [false, 0, null, false]);
});

test("older bills are asked for by name, also after a click that was taken back", async () => {
  const s = setup({
    staffLook: ({ identifier }) => (identifier === "sara" ? new Promise(() => {}) : looks.staffLook({ identifier })),
    staffOlder: ({ identifier }) => ({ ok: true, rows: [bill(identifier === "omar" ? 2 : 1, { state: "paid" })], more: false }),
  });
  await s.choose("omar");
  s.choose("sara");
  await s.choose("omar");
  await s.older();
  assert.deepEqual(s.admin.record.over.map((row) => row.id), [3, 2]);
});

test("a very old bill is chosen, and the pages in between still come", async () => {
  const s = setup({
    staffFind: () => ({ ok: true, rows: [{ identifier: "sara", bill: 1, count: 0, owed: 0 }] }),
    staffLook: ({ identifier, bill: id }) => ({ ...looks.staffLook({ identifier }), one: bill(id, { state: "paid" }) }),
    staffOlder: ({ before }) => ({ ok: true, rows: [bill(before - 1, { state: "paid" }), bill(1, { state: "paid" })], more: false }),
  });
  s.admin.text = "1";
  await s.enter();
  assert.deepEqual([s.admin.view, s.admin.bill, s.admin.record.over.map((row) => row.id)], ["over", 1, [3, 1]]);
  await s.older();
  assert.deepEqual([s.admin.record.over.map((row) => row.id), s.admin.record.more], [[3, 2, 1], false]);
});

test("a change of a bill further down shows up there", async () => {
  const s = setup({
    ...looks,
    staffOlder: () => ({ ok: true, rows: [bill(2, { state: "paid" }), bill(1, { state: "paid" })], more: false }),
    staffCancel: () => ({ ...looks.staffLook({ identifier: "sara" }), value: 0, one: bill(1, { state: "cancelled" }) }),
  });
  await s.choose("sara");
  await s.older();
  s.admin.bill = 1;
  await s.run("staffCancel", { id: 1 });
  assert.deepEqual(s.admin.record.over.map((row) => [row.id, row.state]), [[3, "paid"], [2, "paid"], [1, "cancelled"]]);
  assert.equal(s.admin.record.more, false);
});

test("the answer about somebody who is not shown any more changes nothing", async () => {
  const s = setup({ ...looks, staffClear: () => ({ ok: true, value: 5, person: person("omar"), bills: [], over: [] }) });
  await s.choose("sara");
  await s.run("staffClear", {});
  assert.equal(s.admin.record.open.length, 1);
});
