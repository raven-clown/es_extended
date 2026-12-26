import assert from "node:assert/strict";
import { test } from "node:test";
import { steps } from "../src/lib/match.js";
import { along, axis, corner, day, deedText, kdaOf, mean, part, per, possible, reach, shownOf, track, when, wonBy } from "../src/lib/stats.js";

const L = {
  today: "Today", yesterday: "Yesterday", months: "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec",
  play_kill: "%d kill", play_kills: "%d kills", play_revives: "%d back up", play_in: "%s in %d seconds",
};
const at = (...parts) => Math.floor(new Date(...parts).getTime() / 1000);

test("numbers of somebody who never died or never played are numbers", () => {
  assert.equal(kdaOf({ kills: 7, assists: 1, deaths: 0 }), "8.00");
  assert.equal(kdaOf({ kills: 7, assists: 1, deaths: 3 }), "2.67");
  assert.equal(per(3, 0), "3.00");
  assert.equal(part(1, 3), 33);
  assert.equal(part(0, 0), 0);
  assert.equal(mean([]), 0);
  assert.equal(mean([1, 2, 6]), 3);
});

test("the match on the card is never another one than the one that was asked for and failed", () => {
  const data = { match: { code: "AAAAA" } };
  assert.equal(shownOf(data, "BBBBB", false), data);
  assert.equal(shownOf(data, "BBBBB", true), null);
  assert.equal(shownOf(data, "AAAAA", true), data);
  assert.equal(shownOf(null, "BBBBB", true), null);
});

test("a day is today, yesterday or a date, with the year only when it is another one", () => {
  const now = new Date(2026, 11, 26, 0, 5);
  assert.equal(day(at(2026, 11, 26, 0, 1), L, now), "Today");
  assert.equal(day(at(2026, 11, 25, 23, 59), L, now), "Yesterday");
  assert.equal(day(at(2026, 11, 24, 23, 59), L, now), "24 Dec");
  assert.equal(day(at(2025, 0, 3, 12), L, now), "3 Jan 2025");
  assert.equal(when(at(2026, 11, 25, 9, 4), L, now), "Yesterday 09:04");
});

test("a result is won, lost or a draw for a side", () => {
  assert.deepEqual([wonBy({ winner: 1 }, 1), wonBy({ winner: 1 }, 2), wonBy({ winner: 0 }, 1)], [1, 2, 0]);
});

test("everybody's average is the ring in the middle of the picture", () => {
  assert.deepEqual(reach([1, 2, 9, 0, 3], [1, 1, 1, 0, 0]), [0.5, 1, 1, 0, 1]);
  const [x, y] = corner(0, 10);
  assert.ok(Math.abs(x) < 1e-9 && y === -10);
});

test("an axis has round steps and reaches over the highest value", () => {
  for (const most of [0.4, 1, 3, 7, 12, 48, 101, 990, 25000]) {
    const steps = axis(most);
    assert.ok(steps.at(-1) >= most && steps.length <= 6, `${most}: ${steps}`);
    assert.equal(steps[0], 0);
  }
  assert.deepEqual(axis(0), [0, 1]);
  assert.deepEqual(axis(12), [0, 5, 10, 15]);
});

test("names on the line of the best moment never cover each other", () => {
  const deeds = [[1000, 1], [1050, 1], [1100, 2], [7000, 1]];
  const { spots, gap } = track(deeds, 8000);
  for (let i = 1; i < spots.length; i += 1) assert.ok(spots[i] - spots[i - 1] >= gap - 1e-9);
  assert.ok(spots[0] >= 0 && spots.at(-1) <= 1);
  const full = track(Array.from({ length: 12 }, () => [8000, 1]), 8000).spots;
  assert.ok(full[0] >= 0 && full.at(-1) <= 1);
  assert.deepEqual(track([], 8000).spots, []);
});

test("the line reaches each deed when it happens, and its end at the end", () => {
  const deeds = [[1000, 1], [1050, 1], [7000, 1]];
  const { spots } = track(deeds, 8000);
  deeds.forEach(([ms], i) => assert.ok(Math.abs(along(deeds, spots, 8000, ms) - spots[i]) < 1e-9));
  assert.equal(along(deeds, spots, 8000, 0), 0);
  assert.equal(along(deeds, spots, 8000, 8000), 1);
  assert.equal(along(deeds, spots, 8000, 9000), 1);
  let last = 0;
  for (let ms = 0; ms <= 8000; ms += 50) {
    const now = along(deeds, spots, 8000, ms);
    assert.ok(now >= last);
    last = now;
  }
});

test("the best moment says what was done", () => {
  assert.equal(deedText({ deeds: [[0, 1], [1, 1], [2, 2]], span: 7200 }, L), "2 kills, 1 back up in 8 seconds");
  assert.equal(deedText({ deeds: [[0, 1]], span: 0 }, L), "1 kill");
  assert.equal(deedText({ deeds: [[0, 2]], span: 0 }, L), "1 back up");
});

test("the council can only turn a result into one a match can have", () => {
  assert.ok(possible(3, 2, 3) && possible(0, 0, 3) && possible(1, 2, 3));
  assert.ok(!possible(3, 3, 3) && !possible(4, 1, 3) && !possible(-1, 2, 3));
});

test("the best moment has its place among the big screens only when there is one", () => {
  const names = (final, features) => steps(final, features, { winner: 5, victory: 5 }).map(([name]) => name);
  const features = { winner: true, victory: true, summary: true, play: true };
  const final = { winner: 1, play: 9 };
  assert.deepEqual(names(final, features), ["winner", "victory", "play", "summary"]);
  assert.deepEqual(names({ ...final, play: 0 }, features), ["winner", "victory", "summary"]);
  assert.deepEqual(names(final, { ...features, play: false }), ["winner", "victory", "summary"]);
  assert.deepEqual(names({ ...final, walkover: true }, features), ["summary"]);
});
