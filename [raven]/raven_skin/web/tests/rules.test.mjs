import { test } from "node:test";
import assert from "node:assert/strict";
import { differs, findLocks, lockAt, lockIndex, lockOf, luaText, near, pace, pickPiece, pickStyle, pieces, priceOf, spans, staffPages, strengthOf, touched, wears, windowOf, withLock } from "../src/lib/rules.js";

const torso = { name: "torso", piece: "torso_1", colour: "torso_2", price: 100, rows: [{ key: "torso_1", how: "piece" }, { key: "torso_2", how: "colour" }] };
const beard = { name: "beard", piece: "beard_1", price: 40, rows: [{ key: "beard_1", how: "style" }, { key: "beard_2", how: "opacity" }, { key: "beard_3", how: "tint" }] };

test("only what is different is a change, and each part is paid once", () => {
  const skin = { torso_1: 3, torso_2: 0, beard_1: 0, beard_2: 0 };
  const changes = differs({ torso_1: 5, torso_2: 1, beard_1: 0 }, skin);
  assert.deepEqual(changes, { torso_1: 5, torso_2: 1 });
  const parts = touched([torso, beard], changes);
  assert.deepEqual(parts.map((part) => part.name), ["torso"]);
  assert.equal(priceOf(parts, null), 100);
  assert.equal(priceOf([torso, beard], null), 140);
  assert.equal(priceOf([torso, beard], 25), 25);
  assert.equal(priceOf([], 25), 0);
});

test("a lock is for a body, for a whole piece or for some of its colours", () => {
  const index = lockIndex([
    { part: "torso", sex: 0, pieces: [5, 6], why: "Police" },
    { part: "torso", pieces: [9], colours: [2], why: "VIP" },
  ]);
  assert.equal(lockOf(index, 0, "torso", 6)?.why, "Police");
  assert.equal(lockOf(index, 1, "torso", 6), null);
  assert.equal(lockOf(index, 1, "torso", 9), null);
  assert.equal(lockOf(index, 1, "torso", 9, 2)?.why, "VIP");
  assert.equal(lockOf(index, 1, "torso", 9, 1), null);
  assert.equal(lockOf(index, 1, "pants", 9, 1), null);
});

test("another piece starts with its first colour, going back brings the old one", () => {
  const owned = { torso_1: 3, torso_2: 4 };
  assert.deepEqual(pickPiece(torso, 7, owned), { torso_1: 7, torso_2: 0 });
  assert.deepEqual(pickPiece(torso, 3, owned), { torso_1: 3, torso_2: 4 });
});

test("a style that can not be seen counts as none, picking one makes it visible", () => {
  assert.equal(strengthOf(beard, beard.rows[0]), "beard_2");
  const owned = { beard_1: 0, beard_2: 0 };
  assert.deepEqual(pickStyle(4, "beard_1", "beard_2", owned, owned), { beard_1: 4, beard_2: 10 });
  assert.deepEqual(pickStyle(4, "beard_1", "beard_2", { beard_1: 2, beard_2: 6 }, owned), { beard_1: 4 });
  assert.deepEqual(pickStyle(-1, "beard_1", "beard_2", { beard_1: 4, beard_2: 6 }, owned), { beard_1: 0, beard_2: 0 });
  assert.deepEqual(pickStyle(-1, "beard_1", "beard_2", {}, { beard_1: 4, beard_2: 6 }), { beard_1: -1, beard_2: 0 });
});

test("pieces are found by the start of their number or a word of their name", () => {
  const names = (n) => (n === 12 ? "Red shirt" : "");
  assert.deepEqual(pieces({ least: -1, most: 3 }), [-1, 0, 1, 2, 3]);
  assert.deepEqual(pieces({ least: -1, most: 30, text: "12", names }), [12]);
  assert.deepEqual(pieces({ least: 0, most: 30, text: " shirt", names }), [12]);
  assert.deepEqual(pieces({ least: 0, most: 4, hidden: (n) => n === 2 }), [0, 1, 3, 4]);
});

test("the next one skips what is not in the list", () => {
  assert.equal(near([0, 1, 5, 9], 1, 1), 5);
  assert.equal(near([0, 1, 5, 9], 9, 1), 9);
  assert.equal(near([0, 1, 5, 9], 7, 1), 9);
  assert.equal(near([0, 1, 5, 9], 7, -1), 5);
  assert.equal(near([], 7, -1), 7);
});

test("only the rows that can be seen are drawn", () => {
  assert.deepEqual(windowOf({ top: 0, height: 100, rowHeight: 20, rows: 200 }), { first: 0, last: 7 });
  assert.deepEqual(windowOf({ top: 1000, height: 100, rowHeight: 20, rows: 200 }), { first: 48, last: 57 });
  assert.deepEqual(windowOf({ top: 0, height: 100, rowHeight: 20, rows: 2 }), { first: 0, last: 2 });
});

test("an outfit as a text can be pasted into a config", () => {
  assert.equal(luaText([torso, beard], { torso_1: 5, torso_2: 0 }), "{ torso_1 = 5, torso_2 = 0 }");
  assert.equal(wears({ torso_1: 5, torso_2: 0, x: 1 }, { torso_1: 5, torso_2: 0 }), true);
});

test("locks are found by every word", () => {
  const list = [
    { part: "torso", sex: 0, pieces: [55], why: "Police from grade 2", by: "Mara" },
    { part: "torso", sex: 1, pieces: [48], why: "VIP" },
  ];
  const label = () => "Top";
  assert.equal(findLocks(list, { text: "top police", label }).length, 1);
  assert.equal(findLocks(list, { text: "48", label }).length, 1);
  assert.equal(findLocks(list, { sex: 1, label }).length, 1);
  assert.equal(findLocks(list, { text: "", label }).length, 2);
});

test("the staff menu starts on a page it has", () => {
  assert.deepEqual(staffPages({ canLock: true, copy: true, target: 5 }), { pages: ["try", "locks", "copy"], first: "copy" });
  assert.deepEqual(staffPages({ canLock: false, copy: true, target: null }), { pages: ["try", "copy"], first: "try" });
  assert.deepEqual(staffPages({ canLock: false, copy: false, target: 5 }), { pages: ["try"], first: "try" });
});

test("one lock comes, changes and goes", () => {
  const list = [{ part: "torso", pieces: [5], why: "a" }, { id: 4, part: "mask", sex: 0, pieces: [3], why: "b" }];
  const more = withLock(list, { lock: { id: 5, part: "mask", sex: 0, pieces: [9], why: "c" } });
  assert.deepEqual(more.map((lock) => lock.why), ["a", "b", "c"]);
  assert.deepEqual(withLock(more, { lock: { id: 4, part: "mask", sex: 0, pieces: [3], why: "d" } }).map((lock) => lock.why), ["a", "d", "c"]);
  assert.deepEqual(withLock(more, { gone: 4 }).map((lock) => lock.why), ["a", "c"]);
  assert.equal(withLock(more, { gone: 99 }).length, 3);
});

test("a lock of the config can be for both bodies and for many pieces", () => {
  const list = [
    { id: "c1", part: "torso", pieces: [55, 60, 61, 62], why: "Police" },
    { id: "c2", part: "torso", sex: 1, pieces: [9], colours: [2, 3], why: "VIP" },
  ];
  const label = () => "Top";
  assert.deepEqual([findLocks(list, { sex: 0, label }), findLocks(list, { sex: 1, label }), findLocks(list, { text: "61", label })].map((found) => found.length), [1, 2, 1]);
  assert.equal(lockAt(list, 0, "torso", 61)?.id, "c1");
  assert.equal(lockAt(list, 0, "torso", 61, 2), null);
  assert.equal(lockAt(list, 1, "torso", 9), null);
  assert.equal(lockAt(list, 1, "torso", 9, 3)?.id, "c2");
  assert.equal(lockAt(list, 0, "torso", 9, 3), null);
  assert.deepEqual([[5], [55, 60, 61, 62], [3, 4], []].map(spans), ["5", "55, 60-62", "3, 4", ""]);
});

test("a held button gets faster", () => {
  assert.ok(pace(0).wait > pace(3).wait && pace(3).wait > pace(20).wait);
  assert.ok(pace(40).step > 1);
});
