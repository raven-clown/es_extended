import assert from "node:assert/strict";
import { test } from "node:test";
import { middle } from "../src/lib/clock.js";
import { HOW, PHASE, alive, crew, facing, fade, fresh, kill, left, line, ranked, setBuff, setLive, setPeople, setPhase, setStats, sized, spots, steps } from "../src/lib/match.js";

const L = { round: "Round %d", final_round: "Final round", base_title: "Base", field_title: "Break", final_title: "Over", paused: "Paused" };
const phase = (name, more) => ({ phase: PHASE[name], left: 60000, round: 1, a: 0, b: 0, paused: 0, resume: 0, ...more });
const people = (size) => Array.from({ length: size * 2 }, (_, i) => ({ place: i + 1, id: 100 + i, side: (i % 2) + 1, name: `P${i + 1}` }));
const enter = (more) => fresh({ code: "K7QF2", place: 1, side: 1, arena: 1, size: 3, need: 3, time: 300, a: { name: "A" }, b: { name: "B" }, people: people(3), phase: phase("fight"), ...more }, 1000);

test("the clock runs from what is left and stands still during a pause", () => {
  const match = enter();
  assert.equal(left(match, 1000), 60);
  assert.equal(left(match, 31000), 30);
  assert.equal(left(match, 999000), 0);
  setPhase(match, phase("fight", { left: 30000, paused: 1 }), 31000);
  assert.equal(left(match, 91000), 30);
  assert.equal(match.resumes, 0);
  setPhase(match, phase("fight", { left: 30000, paused: 2, resume: 3000 }), 91000);
  assert.equal(match.resumes, 94000);
});

test("a round tells how long it took, also with a pause in it", () => {
  const match = enter({ time: 60 });
  setPhase(match, phase("fight", { left: 40000, paused: 1 }), 21000);
  setPhase(match, phase("fight", { left: 40000 }), 80000);
  setPhase(match, phase("result", { left: 3000, last: 1, how: HOW.out }), 90000);
  assert.equal(match.took, 30);
});

test("the own side is always on the left with the own person in front", () => {
  const match = enter({ side: 2, place: 4 });
  assert.deepEqual(facing(match), [2, 1]);
  assert.deepEqual(crew(match, 2).map((person) => person.place), [4, 2, 6]);
  assert.deepEqual(crew(match, 1).map((person) => person.place), [1, 3, 5]);
});

test("a kill puts the victim down until the next round", () => {
  const match = enter();
  setBuff(match, { place: 2, buff: 1, seconds: 10 }, 1000);
  const row = kill(match, { killer: 1, victim: 2, weapon: 3, ring: false, head: false });
  assert.deepEqual([row.killer.name, row.victim.name, row.killer.own, row.victim.own, row.me], ["P1", "P2", true, false, true]);
  assert.equal(alive(crew(match, 2)), 2);
  assert.deepEqual(match.people[2].buffs, {});
  assert.equal(match.closer, 1);
  setPhase(match, phase("result", { last: 1 }), 5000);
  assert.equal(match.closer, 1);
  assert.equal(match.people[2].out, true);
  setPhase(match, phase("field"), 9000);
  assert.deepEqual([match.closer, match.people[2].out, match.people[2].health], [0, false, 100]);
});

test("the ring kills without anybody else, and unknown people say nothing", () => {
  const match = enter();
  const row = kill(match, { killer: 0, victim: 3, weapon: 0, ring: true });
  assert.deepEqual([row.killer, row.ring, row.me], [null, true, false]);
  assert.equal(kill(match, { killer: 1, victim: 99 }), null);
  setLive(match, [[99, 10, 10], [1, 40, 60]]);
  setStats(match, [{ place: 99, kills: 9 }]);
  setBuff(match, { place: 99, buff: 1, seconds: 5 }, 0);
  assert.deepEqual([match.people[1].health, match.people[1].armour, match.people[99]], [40, 60, undefined]);
});

test("somebody who comes back in the middle of a round sees who is down", () => {
  const rows = people(3);
  rows[1].out = true;
  rows[3].gone = true;
  const match = enter({ people: rows });
  assert.equal(match.people[2].out, true);
  assert.deepEqual(crew(match, 2).map((person) => person.place), [2, 6]);
  setPeople(match, [{ place: 7, id: 1, side: 1, name: "New" }, { place: 4, id: 103, side: 2, name: "P4" }]);
  assert.equal(match.people[7].kills, 0);
  assert.equal(match.people[4].gone, false);
});

test("buffs run out by themselves and one can be taken away", () => {
  const match = enter();
  setBuff(match, { place: 1, buff: 1, seconds: 5 }, 0);
  setBuff(match, { place: 1, buff: 2, seconds: 9 }, 0);
  const before = match.people[1].buffs;
  fade(match, 4000);
  assert.equal(match.people[1].buffs, before);
  fade(match, 5000);
  assert.deepEqual(Object.keys(match.people[1].buffs), ["2"]);
  setBuff(match, { place: 1, buff: 2, seconds: 0 }, 6000);
  assert.deepEqual(match.people[1].buffs, {});
});

test("the last seconds of a fight count with a decimal, nothing else does", () => {
  const match = enter();
  assert.deepEqual(middle(match, 1000, L, 10), { time: "1:00", note: "Round 1", hot: false });
  assert.deepEqual(middle(match, 52500, L, 10), { time: "8.5", note: "Round 1", hot: true });
  setPhase(match, phase("fight", { left: 8500, paused: 1, deciding: true }), 52500);
  assert.deepEqual(middle(match, 60000, L, 10), { time: "0:09", note: "Paused", hot: false });
  setPhase(match, phase("field", { left: 5000 }), 0);
  assert.deepEqual(middle(match, 0, L, 10), { time: "0:05", note: "Break", hot: false });
});

test("the table is ordered by kills and has room for everybody", () => {
  const rows = [{ place: 1, kills: 2, damage: 10, deaths: 1 }, { place: 2, kills: 2, damage: 90, deaths: 5 }, { place: 3, kills: 4, damage: 0, deaths: 9 }];
  assert.deepEqual(ranked(rows).map((row) => row.place), [3, 2, 1]);
  assert.deepEqual([sized([[6, 58], [99, 25]], 6)[1], sized([[6, 58], [99, 25]], 30)[1], sized([[6, 58], [99, 25]], 200)[1]], [58, 25, 25]);
});

test("the end shows what is turned on, and only the numbers when nobody came back", () => {
  const all = { winner: true, victory: true, summary: true };
  const finale = { winner: 5, victory: 7 };
  const names = (...given) => steps(...given).map(([name]) => name);
  assert.deepEqual(names({}, all, finale), ["winner", "victory", "summary"]);
  assert.deepEqual(names({ walkover: true }, all, finale), ["summary"]);
  assert.deepEqual(names({}, { ...all, winner: false }, finale), ["victory", "summary"]);
  assert.deepEqual(names({}, all, { winner: 0, victory: 7 }), ["victory", "summary"]);
  assert.deepEqual(names({}, {}, finale), []);
});

test("the best one stands in the middle of the winners, whoever left is not there", () => {
  const rows = [{ place: 1, side: 1 }, { place: 2, side: 2, mvp: true }, { place: 3, side: 1, award: 2 }, { place: 5, side: 1, mvp: true }, { place: 7, side: 1, gone: true, award: 1 }];
  assert.deepEqual(line({ winner: 1, people: rows }, 5).map((row) => row.place), [5, 3, 1]);
  assert.deepEqual(line({ winner: 1, people: rows }, 2).map((row) => row.place), [5, 3]);
  assert.equal(line({ winner: 0, people: rows }, 5).length, 4);
  assert.equal(spots(5)[0], 0.5);
  assert.ok(spots(8).every((x) => x > 0.05 && x < 0.95));
  assert.equal(new Set(spots(8).map((x) => x.toFixed(4))).size, 8);
});
