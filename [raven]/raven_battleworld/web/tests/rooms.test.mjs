import assert from "node:assert/strict";
import { test } from "node:test";
import { LOBBY, MODE, NO_LIMIT, capped, draftOf, duelOf, entry, heroOf, keepOf, plan, problem, sorted, termsOf, turn, watchable } from "../src/lib/rooms.js";

const room = (more) => ({ code: "AAAAA", mode: MODE.gangs, state: LOBBY, size: 5, a: { id: 1 }, b: { id: 2 }, countA: 0, countB: 0, ...more });
const me = (more) => ({ gangs: [], citizen: false, inside: null, ...more });
const range = (usual, least, most) => ({ usual, least, most });
const worth = { win: 3, draw: 1, lose: 0 };
const config = {
  arenas: [{}, {}], features: { gangs: true, citizens: true, open: true }, story: true, lock: { tell: true, free: true }, weapons: [{ most: 3 }, { most: NO_LIMIT }],
  room: { size: range(5, 1, 30), need: range(3, 1, 10), time: range(300, 60, 900), revives: range(1, 0, 5), weapons: 1, locker: 4, auto: true, call: true, friendly: false },
  breaks: { field: 60, base: 60, final: 60, limits: range(60, 0, 300) }, points: { on: true, modes: [worth, { win: 2, draw: 1, lose: 0 }, worth] },
};

test("who gets into a room, and what the others read", () => {
  assert.deepEqual(entry(room(), me({ gangs: [2] })), { sides: [2], why: null });
  assert.deepEqual(entry(room(), me({ gangs: [1, 2] })).sides, [1, 2]);
  assert.equal(entry(room(), me({ gangs: [3] })).why, "only_gangs");
  assert.equal(entry(room({ mode: MODE.citizens, b: { id: 0 } }), me({ gangs: [3] })).why, "no_gang_only");
  assert.deepEqual(entry(room({ mode: MODE.citizens, b: { id: 0 } }), me({ citizen: true })).sides, [2]);
  assert.deepEqual(entry(room({ mode: MODE.open, a: { id: 0 }, b: { id: 0 }, countA: 5 }), me()).sides, [2]);
  assert.equal(entry(room({ countB: 5 }), me({ gangs: [2] })).why, "full");
  assert.equal(entry(room({ state: 2 }), me({ gangs: [2] }), false).why, "running_now");
  assert.deepEqual(entry(room({ state: 2 }), me({ gangs: [2] }), true).sides, [2]);
  assert.equal(entry(room(), me({ gangs: [2], inside: "AAAAA" })).why, "your_room");
  assert.deepEqual(entry(room(), me({ gangs: [2], inside: "BBBBB" })), { sides: [], why: null });
});

test("a challenge has the own gang on one side and never on the other", () => {
  const gangs = [{ id: 1 }, { id: 2 }, { id: 3 }];
  const leader = me({ gangs: [2, 3], leads: [3] });
  assert.deepEqual(duelOf({ a: null, b: null }, leader, gangs), { a: gangs[2], b: null });
  assert.deepEqual(duelOf({ a: gangs[0], b: gangs[1] }, leader, gangs), { a: gangs[2], b: null });
  assert.deepEqual(duelOf({ a: gangs[2], b: gangs[0] }, leader, null), { a: gangs[2], b: gangs[0] });
  assert.deepEqual(duelOf({ a: null, b: null }, leader, null), { a: null, b: null });
});

test("a challenge keeps the limits of the config or tighter ones", () => {
  const list = [{ most: 3 }, { most: NO_LIMIT }, { most: 0 }];
  assert.deepEqual(capped([NO_LIMIT, NO_LIMIT, 5], list), [3, NO_LIMIT, 0]);
  assert.deepEqual(capped([0, 2, 0], list), [0, 2, 0]);
  assert.deepEqual(capped([9, 0, NO_LIMIT], list), [3, 0, 0]);
});

test("the page starts with the own room, then with one for the own gang", () => {
  const rooms = [room({ code: "OPEN1", mode: MODE.open }), room({ code: "OURS1", b: { id: 7 } }), room({ code: "THEM1", a: { id: 3 } })];
  assert.equal(heroOf(rooms, me({ gangs: [7], inside: "THEM1" })).code, "THEM1");
  assert.equal(heroOf(rooms, me({ gangs: [7] })).code, "OURS1");
  assert.equal(heroOf(rooms, me()), null);
  // Without a gang there is no room that is theirs
  assert.equal(heroOf([room({ mode: MODE.citizens, b: { id: 0 } })], me({ citizen: true })), null);
});

test("a match can be watched from outside, but never the one of the own gang", () => {
  const own = me({ gangs: [1] });
  const runs = { state: 2, stands: true, a: { id: 2, name: "B" }, b: { id: 3, name: "C" } };
  assert.equal(watchable(room({ ...runs }), own), true);
  assert.equal(watchable(room({ ...runs, stands: undefined }), own), false);
  assert.equal(watchable(room({ ...runs, state: 1 }), own), false);
  assert.equal(watchable(room({ ...runs, b: { id: 1, name: "A" } }), own), false);
  assert.equal(watchable(room({ ...runs }), { ...own, inside: "ABCDE" }), false);
  assert.equal(watchable(room({ ...runs, mode: MODE.open, a: { id: 0 }, b: { id: 0 } }), own), true);
});

test("waiting rooms come first, then the fuller ones", () => {
  const rooms = [room({ code: "RUN11", state: 2, countA: 5 }), room({ code: "FEW11", countA: 1 }), room({ code: "MANY1", countA: 4, countB: 2 }), room({ code: "ALSO1", countA: 1 })];
  assert.deepEqual(sorted(rooms).map((one) => one.code), ["MANY1", "ALSO1", "FEW11", "RUN11"]);
});

test("a new room starts from the last one, but never from values that are not allowed", () => {
  const usual = draftOf(config, null);
  assert.deepEqual([usual.mode, usual.size, usual.need, usual.limits], [MODE.gangs, 5, 3, [3, NO_LIMIT]]);
  const again = draftOf(config, { ...keepOf(usual), size: 20, mode: MODE.citizens, limits: [0, 9], friendly: true });
  assert.deepEqual([again.size, again.mode, again.win, again.limits, again.friendly], [20, MODE.citizens, 2, [0, 9], true]);
  const broken = draftOf(config, { size: 400, need: "3", arena: 9, mode: 8, locker: 0, limits: "x", auto: 1, weapons: 7 });
  assert.deepEqual([broken.size, broken.need, broken.arena, broken.mode, broken.locker, broken.auto, broken.weapons], [5, 3, 1, MODE.gangs, 4, true, 1]);
  assert.deepEqual([draftOf(config, { weapons: 3, kit: 2 }).weapons, draftOf({ ...config, kits: [{}] }, { weapons: 3, kit: 2 }).weapons, draftOf({ ...config, kits: [{}] }, { weapons: 3, kit: 2 }).kit], [1, 3, 1]);
  assert.deepEqual(draftOf(config, { mode: MODE.gangs }, false).modes, [MODE.open]);
  assert.equal(draftOf(config, { mode: MODE.gangs }, false).mode, MODE.open);
});

test("only what belongs to the kind of match goes to the server", () => {
  const draft = { ...draftOf(config, null), a: { id: 1, name: "A" }, b: { id: 2, name: "B" }, password: "x" };
  const gangs = termsOf(draft);
  assert.deepEqual([gangs.a, gangs.b, gangs.password, gangs.modes], [1, 2, undefined, undefined]);
  const open = termsOf({ ...draft, mode: MODE.open });
  assert.deepEqual([open.a, open.b, open.password], [undefined, undefined, "x"]);
  assert.deepEqual([gangs.kit, termsOf({ ...draft, weapons: 3 }).kit], [undefined, 1]);
  assert.equal(problem({ mode: MODE.gangs, a: {}, b: null }), "pick_gang");
  assert.equal(problem({ mode: MODE.citizens, a: {}, b: null }), null);
  assert.equal(problem({ mode: MODE.open, a: null, b: null }), null);
});

test("a limit goes from one to the most and then to none", () => {
  assert.deepEqual([turn(1, 1, 30), turn(1, -1, 30), turn(30, 1, 30), turn(NO_LIMIT, -1, 30), turn(NO_LIMIT, 1, 30)], [2, 1, NO_LIMIT, 30, NO_LIMIT]);
});

test("the drawing of an arena stays in its box, however far the bases are", () => {
  const map = plan({ x: 100, y: 100, radius: 40, bases: [{ x: 100, y: 190, base: 8 }, { x: 100, y: 60, base: 8 }], base: 8 });
  assert.equal(map.bases[0].x, 50);
  assert.ok(map.bases[0].y >= 0 && map.bases[0].y < 50 && map.bases[1].y > 50);
  assert.ok(map.ring < 46);
});
