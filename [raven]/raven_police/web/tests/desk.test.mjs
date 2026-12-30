import assert from "node:assert/strict";
import { test } from "node:test";
import { EMPTY, actions, callable, cases, kind, merge } from "../src/lib/desk.js";
import { birth, clock, distance, legible, letters, when } from "../src/lib/format.js";
import { around, beside, readable, short } from "../src/lib/labels.js";

const L = { you: "You", meters: "{n} m", kilometers: "{n} km", months: "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec" };
const NOW = 100000;
const row = (id, n, more) => ({ id, n, kind: 1, x: 0, y: 0, at: NOW - 60, till: NOW + 240, count: 1, crew: [], ...more });
const full = (more) => merge(EMPTY, {
  full: true, me: { id: 1, board: true, take: true }, officers: [{ id: 1, name: "Kim" }, { id: 2, name: "Joel" }], cases: [row(7, 1), row(8, 2, { x: 300, y: 400 }), row(9, 3, { crew: [2] })], moves: [1, 0, 0, 10, 2, 50, 0, 90],
  latest: [{ id: 5 }], ...more,
});

test("a change touches only what it names, a full one starts over", () => {
  const board = full();
  const next = merge(board, { cases: [row(7, 1, { count: 2 })], over: [8], left: [2], moves: [1, 5, 5, 20] });
  assert.deepEqual([...next.cases.keys()], [7, 9]);
  assert.equal(next.cases.get(7).count, 2);
  assert.deepEqual([[...next.officers.keys()], [...next.moves.keys()]], [[1], [1]]);
  assert.deepEqual([next.latest, next.me], [board.latest, board.me]);
  assert.equal(board.cases.size, 3);
  assert.equal(merge(board, {}).cases, board.cases);
  assert.deepEqual([...merge(next, { full: true, cases: [row(1, 1)] }).cases.keys()], [1]);
});

test("an empty list of the game arrives as an object", () => {
  const board = full({ latest: {}, cases: [row(7, 1, { crew: {} })] });
  assert.deepEqual([board.latest, cases(board, NOW, L)[0].crew], [[], []]);
});

test("an arrow turns the short way", () => {
  let board = merge(EMPTY, { moves: [1, 0, 0, 350] });
  const before = board.moves.get(1).turn;
  board = merge(board, { moves: [1, 0, 0, 10] });
  assert.equal(board.moves.get(1).turn - before, -20);
});

test("the own case is first, then the open ones, the taken ones last", () => {
  const list = cases(full(), NOW, L);
  assert.deepEqual(list.map((entry) => [entry.id, entry.state]), [[7, "open"], [8, "open"], [9, "taken"]]);
  assert.deepEqual([list[1].meters, list[1].waited, list[1].left, list[2].names], [500, 60, 240, ["Joel"]]);
  const mine = cases(merge(full(), { cases: [row(8, 2, { crew: [1, 2] })] }), NOW, L);
  assert.deepEqual([mine[0].id, mine[0].state, mine[0].names], [8, "mine", ["You", "Joel"]]);
});

test("without a place of our own there is no distance", () => {
  assert.equal(cases(full({ moves: [] }), NOW, L)[0].meters, null);
  assert.equal(distance(null, L), "");
});

test("only who goes to a case can call back, and only where the phone knows who asked", () => {
  const of = (crew, call) => callable(cases(merge(full(), { cases: [row(7, 1, { crew, call })] }), NOW, L).find((entry) => entry.id === 7));
  assert.deepEqual([of([1], "police"), of([2, 1], "police"), of([1]), of([2], "police"), of([], "police")], [true, true, false, false, false]);
});

test("a case only has the buttons that would work", () => {
  const of = (board, id) => actions(cases(board, NOW, L).find((entry) => entry.id === id), board, 2);
  assert.deepEqual([of(full(), 7), of(full(), 9)], [["take"], ["join"]]);
  const first = merge(full(), { cases: [row(8, 2, { crew: [1, 2] })] });
  assert.deepEqual([of(first, 8), of(first, 7), of(first, 9)], [["finish", "leave"], [], []]);
  assert.deepEqual(of(merge(full(), { cases: [row(8, 2, { crew: [2, 1] })] }), 8), ["leave"]);
  assert.deepEqual(of(merge(full(), { cases: [row(9, 3, { crew: [2, 3] })] }), 9), []);
  assert.deepEqual(of(full({ me: { id: 1, board: true, take: false } }), 7), []);
});

test("the name of a kind: its own title, the one of the config, or what was saved when the kind is gone", () => {
  assert.deepEqual([kind({ title: "Fuse box", kind: 1 }, ["Theft"]), kind({ kind: 1 }, ["Theft"]), kind({ kind: "old" }, ["Theft"]), kind({ kind: 9 }, ["Theft"])], ["Fuse box", "Theft", "old", ""]);
});

test("times, distances and days", () => {
  assert.deepEqual([clock(42), clock(118), clock(3725), clock(-3)], ["0:42", "1:58", "1:02:05", "0:00"]);
  assert.deepEqual([distance(640.4, L), distance(3420, L), distance(12400, L)], ["640 m", "3.4 km", "12 km"]);
  const day = new Date(2026, 6, 2, 20, 12).getTime() / 1000;
  assert.deepEqual([when(day, day + 60, L), when(day, day + 86400, L)], ["20:12", "2 Jul 20:12"]);
});

test("a day of birth is read in the ways it is saved, anything else stands as it is", () => {
  assert.deepEqual(["02/07/2001", "2001-07-02", "2.7.2001", "13/13/2001", "unknown", undefined].map((text) => birth(text, L)), ["2 Jul 2001", "2 Jul 2001", "2 Jul 2001", "13/13/2001", "unknown", ""]);
});

test("the letters instead of a picture", () => {
  assert.deepEqual([letters("Ivy Marsh"), letters("ivy"), letters("เมธัส แก้วใส"), letters("Ana de Luz"), letters("")], ["IM", "I", "มก", "AL", ""]);
});

test("a dark color of a gang is made readable, what is no color is left out", () => {
  assert.deepEqual([legible("#ffffff"), legible("fff"), legible("red; x: url(a)"), legible(undefined)], ["rgb(255, 255, 255)", "rgb(255, 255, 255)", null, null]);
  const [r, g, b] = legible("#000000").match(/\d+/g).map(Number);
  assert.ok((0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 >= 0.45);
});

test("names on the map do not stand on each other", () => {
  const spot = { x: 0, y: 0 };
  const next = { x: 20, y: 4 };
  const shown = readable([{ at: spot, r: 9 }, { at: next, r: 9 }], [{ key: "a", at: spot, box: beside(spot, "Kim") }, { key: "b", at: next, box: beside(next, "Joel") }]);
  assert.deepEqual([...shown], ["b"]);
  assert.deepEqual([short("Maximiliana Featherstonehaugh"), short("Kim Lee")], ["Maximiliana", "Kim Lee"]);
});

test("the map starts with everything that is open, not closer than makes sense", () => {
  const start = { x: 1, y: 1, z: 1 };
  const rule = { least: 0.06, most: 0.16, start };
  assert.equal(around([], { wide: 500, high: 500 }, rule), start);
  assert.deepEqual(around([{ x: 10, y: 20 }], { wide: 500, high: 500 }, rule), { x: 10, y: 20, z: 0.16 });
  assert.deepEqual(around([{ x: 0, y: 0 }, { x: 5000, y: 2000 }], { wide: 500, high: 500 }, rule), { x: 2500, y: 1000, z: 0.1 });
});
