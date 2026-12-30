import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { CLOSED, PUSH, TAKEN, WAITING, change, counted, doneAfter, inOrder, readDone, readLine, readRequest, stateAfter } from "../src/lib/request.js";
import { ALL, OFF, SILENT, STILL, chosen, isLocked, listOf, saysOf } from "../src/lib/work.js";

const read = (path) => readFileSync(new URL(path, import.meta.url), "utf8");
const texts = read("../../config/config.locale.lua");
const has = (key) => assert.match(texts, new RegExp(`\\n    ${key} = "`), key);
const row = (id, more = {}) => {
  const r = [id, 1, WAITING, 0, false, "Kim", "0812345678", false, 1200, 0, 5, 1, "Help", 0, 0, false, false, false];
  for (const [i, v] of Object.entries(more)) r[i] = v;
  return r;
};

test("a row of the game becomes a request", () => {
  const r = readRequest(row(7));
  assert.deepEqual([r.id, r.state, r.takerName, r.name, r.x, r.what, r.body, r.unread, r.holder, r.ends], [7, WAITING, null, "Kim", 1200, 1, "Help", 0, false, null]);
  assert.deepEqual(readRequest(row(7, { 5: false, 6: false, 8: false, 11: false, 17: ["caught"] })).ends, ["caught"]);
  assert.equal(readRequest(row(7, { 8: false })).x, null);
  assert.equal(readRequest(row(7, { 17: {} })).ends, null);
  const line = readLine((id) => id * 2)([4, 8, 1, "Got it", "Reed", false]);
  assert.deepEqual([line.at, line.sender, line.by, line.face], [8, 8, "Reed", null]);
});

test("own requests stand first, then the ones that wait, and only what needs somebody counts", () => {
  const list = [row(1), row(2, { 2: TAKEN, 3: 8 }), row(3, { 2: TAKEN, 3: 1, 14: 2, 15: true }), row(4), row(5, { 16: true })].map(readRequest);
  assert.deepEqual(inOrder(list).map((r) => r.id), [3, 5, 4, 1, 2]);
  assert.equal(counted(list), 4);
});

test("a finished request stays for a while for whoever had it", () => {
  const r = readRequest(row(1, { 2: TAKEN, 3: 1, 15: true }));
  const list = doneAfter([], r, 600, 1000);
  assert.deepEqual([list[0].state, list[0].holder, list[0].until], [CLOSED, false, 601000]);
  assert.equal(doneAfter(list, r, undefined, 1000), list);
  assert.equal(doneAfter(list, undefined, 600, 1000), list);
  assert.equal(doneAfter(list, r, 60, 1000).length, 1);
  assert.deepEqual([readDone(1000)([row(4), 30])].map((d) => [d.id, d.until]), [[4, 31000]]);
  for (const key of ["desk_call", "desk_done", "desk_until", "desk_hides", "service_on", "service_off", "service_place", "service_placed"]) has(key);
});

test("one change of the game changes one request", () => {
  let list = change([], PUSH.fresh, [row(1), 0]);
  list = change(list, PUSH.row, [row(2)]);
  list = change(list, PUSH.message, [1, 9, 1, "And now?", 0, 0, false, false, 3]);
  assert.deepEqual([list[0].body, list[0].unread, list[0].last, list[1].body], ["And now?", 3, 9, "Help"]);
  list = change(list, PUSH.taken, [1, 8, "Reed"]);
  assert.deepEqual([list[0].state, list[0].takerName, list[0].holder, list[0].unread], [TAKEN, "Reed", false, 0]);
  assert.equal(change(list, PUSH.row, [row(1)]).length, 2);
  assert.deepEqual(change(list, PUSH.closed, [1]).map((r) => r.id), [2]);
  assert.deepEqual(change(list, PUSH.taken, [99, 8, "Reed"]), list);
});

test("the chat of the caller says how it stands", () => {
  let at = stateAfter(null, null, 1, "Help");
  assert.deepEqual(at, { state: WAITING, name: null });
  at = stateAfter(at.state, at.name, 5, "desktaken Sergeant Reed");
  assert.deepEqual(at, { state: TAKEN, name: "Sergeant Reed" });
  assert.deepEqual(stateAfter(at.state, at.name, 1, "deskclosed"), at);
  assert.deepEqual(stateAfter(at.state, at.name, 5, "deskback"), { state: WAITING, name: null });
  assert.deepEqual(stateAfter(at.state, at.name, 5, "deskclosed"), { state: null, name: null });
  assert.equal(CLOSED, 3);
});

test("a row says what is left of it", () => {
  assert.deepEqual([0, OFF, SILENT, SILENT | STILL, ALL - OFF].map((bits) => saysOf(bits)), ["on", "off", "work_some", "work_only_banner", "work_only_list"]);
  assert.equal(saysOf(SILENT, ["sound", "vibration"]), "work_only_vibration");
  const rule = { off: ["others"], locked: ["new"] };
  assert.deepEqual([chosen({}, rule, "others"), chosen({ others: 0 }, rule, "others"), chosen({ new: 1 }, rule, "new"), chosen(undefined, rule, "call")], [OFF, 0, 0, 0]);
  assert.deepEqual([isLocked({ locked: {} }, "new"), listOf({})], [false, []]);
});

test("the numbers are the same in the game", () => {
  const work = read("../../shared/domain/work.lua");
  assert.match(work, /Work\.OFF, Work\.SILENT, Work\.STILL, Work\.HIDDEN = 1, 2, 4, 8/);
  assert.match(read("../../shared/domain/request.lua"), /Request\.WAITING, Request\.TAKEN, Request\.CLOSED = 1, 2, 3/);
});

test("everything the game can say about a request has a text", () => {
  const events = read("../../shared/domain/request.lua").match(/Request\.EVENTS = \{(.+?)\}/)[1];
  for (const [, name] of events.matchAll(/(\w+) = true/g)) has(`event_desk${name}`);
  has("event_desktaken_by");
  // The first four can be chosen by who closes a case, the rest is for scripts
  const ends = [...read("../../../raven_police/shared/domain/wire.lua").match(/Wire\.ENDS = \{(.+?)\}/)[1].matchAll(/"(\w+)"/g)].map((m) => m[1]).slice(0, 4);
  assert.deepEqual(ends, ["caught", "fined", "nobody", "false"]);
  for (const name of ends) has(`desk_end_${name}`);
  const own = read("../../shared/domain/work.lua").match(/Work\.OWN = \{(.+?)\}/)[1];
  for (const [, name] of own.matchAll(/"(\w+)"/g)) { has(`work_${name}`); has(`work_${name}_text`); }
  for (const name of ["down", "queue"]) { has(`work_${name}`); has(`work_${name}_text`); }
  for (const name of ["list", "sound", "vibration", "banner"]) has(`work_only_${name}`);
  for (const [, name] of read("../../config/config.calls.lua").matchAll(/\{ name = "(\w+)", number/g)) has(`service_${name}`);
});

test("every refusal of the server has a text", () => {
  const codes = new Set([...(read("../../server/requests.lua") + read("../../server/work.lua")).matchAll(/"((?:desk|work)_\w+)"/g)].map((m) => m[1]));
  assert.ok(codes.size > 6);
  for (const code of codes) if (!/^(desk_messages|desk_writers|desk_requests)$/.test(code)) has(code);
});
