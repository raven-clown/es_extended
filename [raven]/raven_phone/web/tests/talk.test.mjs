import { test } from "node:test";
import assert from "node:assert/strict";
import * as T from "../src/lib/talk.js";

const id = (ms, n = 0) => (ms - 1767225600000) * 256 + n;
const at = (day, hour, minute) => new Date(2026, 11, day, hour, minute).getTime();
const say = (when, sender, kind = T.TEXT) => ({ id: id(when), key: id(when), at: when, sender, kind, body: "x" });

test("a message knows when it was written", () => {
  assert.equal(T.timeOf(id(at(24, 9, 30), 17)), at(24, 9, 30));
  assert.equal(T.timeOf(0), 1767225600000);
});

test("each kind of message is read", () => {
  assert.deepEqual(T.readBody(T.PLACE, "12.5 -809.2"), { x: 12.5, y: -809.2 });
  assert.deepEqual(T.readBody(T.CARD, "0812245518 May from work"), { number: "0812245518", name: "May from work" });
  assert.deepEqual(T.readBody(T.PICTURE, "k3f0x9a2m7qd 900 1200 the harbour"), { name: "k3f0x9a2m7qd", width: 900, height: 1200, text: "the harbour" });
  assert.deepEqual(T.readBody(T.PICTURE, "k3f0x9a2m7qd 900 1200"), { name: "k3f0x9a2m7qd", width: 900, height: 1200, text: "" });
  assert.deepEqual(T.readBody(T.EVENT, "name End of the road"), { what: "name", name: "End of the road" });
  assert.deepEqual(T.readBody(T.EVENT, "nick May Lee\tThe boss"), { what: "nick", name: "May Lee", extra: "The boss" });
  assert.deepEqual(T.readBody(T.EVENT, "nick May\t"), { what: "nick", name: "May", extra: "" });
  assert.deepEqual(T.readBody(T.DATE, "12 1798000000 Race at the harbour"), { id: 12, at: 1798000000, title: "Race at the harbour" });
  assert.deepEqual(T.readBody(T.TEXT, "<b>hi</b>"), { text: "<b>hi</b>" });
});

test("messages of one person close together are one block, days are split", () => {
  const out = T.lines([say(at(23, 23, 58), 2), say(at(24, 0, 1), 2), say(at(24, 0, 2), 2), say(at(24, 0, 20), 2), say(at(24, 0, 21), 1)]);
  assert.equal(out.filter((v) => v.day).length, 2);
  assert.deepEqual(out.filter((v) => v.m).map((v) => [v.first, v.last]), [[true, true], [true, false], [false, true], [true, true], [true, true]]);
  assert.equal(new Set(out.map((v) => v.key)).size, out.length);
});

test("a day that comes twice does not break the list", () => {
  const out = T.lines([say(at(23, 12, 0), 2), say(at(24, 12, 0), 2), { ...say(at(23, 13, 0), 1), key: "w1" }]);
  assert.equal(out.filter((v) => v.day).length, 3);
  assert.equal(new Set(out.map((v) => v.key)).size, out.length);
});

test("two lists become one without doubles", () => {
  const a = [say(at(24, 1, 0), 1), say(at(24, 1, 2), 1)];
  const b = [say(at(24, 1, 1), 2), { ...say(at(24, 1, 2), 1), kind: T.GONE }];
  const all = T.merge(a, b);
  assert.deepEqual(all.map((m) => m.sender), [1, 2, 1]);
  assert.equal(all[2].kind, T.GONE);
});

test("a message in a group is read when everybody read it", () => {
  assert.equal(T.reached(10, [{ read: 0, reached: 0 }]), 0);
  assert.equal(T.reached(10, [{ read: 0, reached: 10 }, { read: 10, reached: 10 }]), 1);
  assert.equal(T.reached(10, [{ read: 12, reached: 12 }, { read: 10, reached: 10 }]), 2);
  assert.equal(T.reached(10, []), 0);
});

test("reactions are counted, the own one is known", () => {
  assert.deepEqual(T.countReactions({ 1: 4, 2: 1, 3: 1 }, 1), [{ kind: 1, count: 2, mine: false }, { kind: 4, count: 1, mine: true }]);
  assert.deepEqual(T.countReactions(undefined, 1), []);
});

test("pictures keep their shape and pinned chats stay on top", () => {
  assert.deepEqual(T.frame(900, 1200), { width: 240, height: 320 });
  assert.deepEqual(T.frame(1920, 1080), { width: 250, height: 141 });
  assert.deepEqual(T.pinnedFirst([{ flags: 0, last: 9 }, { flags: 2, last: 1 }, { flags: 1, last: 10 }]).map((r) => r.last), [1, 10, 9]);
});

test("an envelope keeps its secrets and ends by itself", () => {
  const one = T.readEnvelope([77, "open", 2, 5, false, false, false, 100, "Good luck", "sun", true]);
  assert.deepEqual(one, { message: 77, state: "open", left: 2, shares: 5, amount: null, own: false, mine: null, till: 100, wish: "Good luck", design: "sun", random: true });
  assert.equal(T.readEnvelope([77, "empty", 0, 1, 90, true, 0, 100, false, false, false]).mine, 0);
  assert.equal(T.stateOf(one, 99999), "open");
  assert.equal(T.stateOf(one, 100000), "over");
  assert.equal(T.stateOf({ ...one, state: "empty" }, 100000), "empty");
});

test("money cards are read", () => {
  assert.deepEqual(T.readBody(T.ENVELOPE, "8123456789"), { id: 8123456789 });
  assert.deepEqual(T.readBody(T.ACCOUNT, "1004827153"), { number: "1004827153" });
  assert.deepEqual(T.readBody(T.BILL, "8123456789 350 4 noodles for two"), { id: 8123456789, amount: 350, count: 4, note: "noodles for two" });
  assert.deepEqual(T.readBody(T.BILL, "8123456789 350 1 "), { id: 8123456789, amount: 350, count: 1, note: "" });
  assert.deepEqual(T.readBody(T.PAID, "481973 3 1200 fuel"), { ref: "481973", uid: 3, amount: 1200, note: "fuel" });
});
