import assert from "node:assert/strict";
import { test } from "node:test";
import { EMPTY, actions, callable, card, cases, ending, free, groups, merge, ranked, span, time, waiting, when } from "../src/lib/desk.js";

const L = {
  minutes: "{n} min", hours: "{n} h", today: "Today", yesterday: "Yesterday", months: "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec",
  paid: "Paid", unpaid: "Not paid yet", cancelled: "Cancelled", free: "Free", end_giveup: "Gave up",
};
const NOW = 100000;
const setup = { dispatch: { queue: true, more: true }, list: true, most: 2 };
const row = (n, called, more) => ({ n, name: `P${n}`, x: 0, y: 0, called, want: 1, count: 1, calls: 1, medics: [], ...more });
const medic = (id, state, more) => ({ id, name: `M${id}`, state, since: NOW, ...more });
const full = (more) => merge(EMPTY, {
  full: true, info: [true, 3, 200], me: [1, true, false], medics: [medic(1, "queue", { place: 1 }), medic(2, "queue", { place: 2 }), medic(3, "busy", { case: 9 }), medic(4, "out")],
  cases: [row(7, NOW - 50), row(8, NOW - 300, { x: 900 }), row(9, NOW - 500, { x: 30, y: 40, medics: [3] })], moves: [1, 0, 0, 10, 3, 30, 0, 90], ...more,
});

test("a change touches only what it names, a full one starts over", () => {
  const board = full();
  const next = merge(board, { cases: [row(7, NOW - 50, { asked: 2 })], over: [8], left: [4], moves: [1, 5, 5, 20] });
  assert.deepEqual([...next.cases.keys()], [7, 9]);
  assert.equal(next.cases.get(7).asked, 2);
  assert.deepEqual([...next.medics.keys()], [1, 2, 3]);
  assert.deepEqual([next.info, next.me], [board.info, board.me]);
  assert.equal(board.cases.size, 3);
  assert.equal(merge(board, {}).cases, board.cases);
  assert.deepEqual([...merge(next, { full: true, cases: [row(1, NOW)] }).cases.keys()], [1]);
});

test("an arrow turns the short way", () => {
  let board = merge(EMPTY, { moves: [1, 0, 0, 350] });
  const before = board.moves.get(1).turn;
  board = merge(board, { moves: [1, 0, 0, 10] });
  assert.equal(board.moves.get(1).turn - before, -20);
});

test("the own case is first, then who waited longest or is nearest, and the taken ones last", () => {
  assert.deepEqual(cases(full(), "long", NOW).map((entry) => entry.n), [8, 7, 9]);
  assert.deepEqual(cases(full(), "near", NOW).map((entry) => entry.n), [7, 8, 9]);
  const asked = merge(full(), { cases: [row(7, NOW - 50, { asked: 1 })] });
  assert.deepEqual(cases(asked, "long", NOW).map((entry) => [entry.n, entry.state]), [[7, "asked"], [8, "open"], [9, "taken"]]);
  assert.equal(waiting(cases(full(), "long", NOW)), 2);
});

test("a case knows how long is left, how far it is and who goes there", () => {
  const [entry] = cases(merge(full(), { cases: [row(8, NOW - 300, { x: 900, till: NOW + 100 })] }), "long", NOW);
  assert.deepEqual([entry.waited, entry.left, entry.part, entry.meters], [300, 100, 0.75, 900]);
  const taken = cases(full(), "long", NOW).at(-1);
  assert.deepEqual([taken.names, taken.left, taken.part, taken.meters], [["M3"], null, 0, 50]);
  assert.equal(cases(merge(full(), { cases: [row(8, NOW + 5)] }), "long", NOW).find((one) => one.n === 8).waited, 0);
});

test("the crew is grouped, a busy medic shows how far they still have to go", () => {
  const list = groups(full());
  assert.deepEqual([list.queue, list.busy, list.out].map((part) => part.map((one) => one.id)), [[1, 2], [3], [4]]);
  assert.deepEqual([list.busy[0].goes.n, list.busy[0].meters], [9, 40]);
  assert.deepEqual([list.queue[0].me, list.queue[0].meters, list.out[0].meters], [true, null, null]);
});

test("only who goes to a case can call back, and only where the phone knows who asked", () => {
  const of = (medics, call) => callable(cases(merge(full(), { cases: [row(7, NOW, { medics, call })] }), "long", NOW).find((entry) => entry.n === 7));
  assert.deepEqual([of([1], 3), of([2, 1], 3), of([1]), of([2], 3), of([], 3)], [true, true, false, false, false]);
});

test("a case only has the buttons that would work", () => {
  const board = full();
  const find = (from, n) => cases(from, "long", NOW).find((entry) => entry.n === n);
  assert.deepEqual(actions(find(board, 7), board, setup), ["take"]);
  assert.deepEqual(actions(find(board, 9), board, setup), []);
  assert.deepEqual(actions(find(board, 7), board, { ...setup, list: false }), []);
  const manual = merge(board, { info: [false, 3, 200] });
  assert.deepEqual(actions(find(manual, 7), manual, { ...setup, list: false }), ["take"]);
  const asked = merge(board, { cases: [row(7, NOW, { asked: 1 }), row(8, NOW, { asked: 2 })] });
  assert.deepEqual([actions(find(asked, 7), asked, setup), actions(find(asked, 8), asked, setup)], [["take", "pass"], []]);
  const busy = merge(board, { cases: [row(7, NOW, { medics: [1] })], medics: [medic(1, "busy", { case: 7 })] });
  assert.deepEqual([actions(find(busy, 7), busy, setup), actions(find(busy, 8), busy, setup)], [["more", "release"], []]);
  assert.deepEqual(actions(find(busy, 7), busy, { ...setup, most: 1 }), ["release"]);
});

test("a leader sends somebody who is free, nobody else can", () => {
  const board = full();
  const [entry] = cases(board, "long", NOW);
  assert.deepEqual(free(entry, board, setup).map((one) => one.id), [2, 4]);
  assert.deepEqual(free({ ...entry, crew: [8, 9] }, board, setup), []);
  assert.deepEqual(free(entry, merge(board, { me: [1, false, false] }), setup), []);
});

test("times are short and dates say today and yesterday", () => {
  assert.deepEqual([span(-5, L), span(59, L), span(3600, L), span(5460, L)], ["0 min", "0 min", "1 h", "1 h 31 min"]);
  const at = (...parts) => new Date(...parts).getTime() / 1000;
  const now = at(2026, 0, 1, 0, 30);
  assert.deepEqual([when(at(2026, 0, 1, 0, 5), now, L), when(at(2025, 11, 31, 23, 58), now, L), when(at(2025, 11, 30, 8, 4), now, L)], ["Today 00:05", "Yesterday 23:58", "30 Dec 08:04"]);
  assert.deepEqual([time(undefined), time(0), time(222)], ["", "0:00", "3:42"]);
});

test("an old case says what became of its bill, or how it ended without a medic", () => {
  const text = (more) => ending({ how: "medic", fee: 0, paid: 0, ...more }, L).text;
  assert.deepEqual([text({ fee: 500, paid: 500 }), text({ fee: 500, open: true }), text({ fee: 500 }), text({}), text({ how: "giveup" }), text({ how: "other" })], ["Paid", "Not paid yet", "Cancelled", "Free", "Gave up", "other"]);
});

test("the list of medics can be sorted by everything it shows, without a time is last", () => {
  const rows = [
    { name: "B", cases: 2, arrive: 90, duty: 10, fees: 5 }, { name: "A", cases: 2, duty: 30, fees: 5 }, { name: "C", cases: 9, arrive: 200, duty: 20, fees: 1 }, { name: "D", cases: 1, duty: 1, fees: 0 },
  ];
  const order = (sort) => ranked(rows, sort).map((entry) => entry.name).join("");
  assert.deepEqual([order("cases"), order("arrive"), order("duty"), order("fees")], ["CABD", "BCAD", "ACBD", "ABCD"]);
  assert.equal(rows[0].name, "B");
});

test("only one card is on the screen, the question first", () => {
  assert.deepEqual([card({}, {}, []), card(null, {}, []), card(null, null, [1, 2, 3]), card(null, null, null)], ["offer", "job", "queue", null]);
});
