import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { createMatch } from "../src/lib/match.js";
import { GAMES } from "../src/lib/games/index.js";
import { nameOf } from "../src/lib/keys.js";

const BASE = { delay: 500, pause: 300, rounds: 1, misses: 0, time: 20000, speed: 1, faster: 1, keys: ["E"], zone: 20, perfect: 25 };

function play(note, seed = 7) {
  const sounds = [];
  const world = { now: 0, over: null, sounds };
  let state = seed;
  const random = () => {
    state = (state * 16807) % 2147483647;
    return state / 2147483647;
  };
  const match = createMatch({ ...BASE, ...note }, 0, { random, over: (end) => (world.over = end), sound: (name) => sounds.push(name) });
  world.match = match;
  world.view = () => match.view();
  world.run = (ms, until) => {
    for (const stop = world.now + ms; world.now < stop && !world.over; ) {
      world.now += 10;
      match.tick(world.now);
      if (until?.(match.view())) return true;
    }
    return false;
  };
  world.tap = (key = "E") => {
    match.press(key);
    match.release(key);
  };
  world.run(500);
  return world;
}
const middle = (view) => Math.abs(view.at - view.from - view.size / 2) < 0.02;

test("nothing counts before the game begins", () => {
  const match = createMatch({ ...BASE, game: "bar", pass: 1300 }, 0);
  match.tick(100);
  match.press("E");
  assert.equal(match.view().misses, 0);
  assert.equal(match.view().phase, "ready");
});

test("bar: the zone wins, its middle is perfect and the rest is a mistake", () => {
  const good = play({ game: "bar", pass: 1300, rounds: 2 });
  for (let i = 0; i < 2; i += 1) {
    assert.ok(good.run(5000, (view) => view.phase === "play" && middle(view)));
    good.tap();
  }
  assert.deepEqual(good.over, { reason: "won", perfect: 2, misses: 0 });

  const bad = play({ game: "bar", pass: 1300, misses: 1 });
  bad.run(5000, (view) => view.at < view.from - 0.05);
  bad.tap();
  assert.equal(bad.view().mark, "miss");
  bad.tap();
  assert.equal(bad.view().misses, 1, "a second press in the pause is not a second mistake");
  bad.run(5000, (view) => view.phase === "play" && view.at < view.from - 0.05);
  bad.tap();
  assert.deepEqual(bad.over, { reason: "lost", perfect: 0, misses: 2 });
});

test("bar: the marker stays on the bar at any speed", () => {
  const world = play({ game: "bar", pass: 60 });
  world.run(3000, (view) => assert.ok(view.at >= 0 && view.at <= 1) || false);
});

test("ring: the right key in the zone, and a needle that goes by is a mistake", () => {
  const good = play({ game: "ring", pass: 2000, first: 0.35, keys: ["W", "A"] });
  good.run(5000, middle);
  good.tap(good.view().key);
  assert.equal(good.over.reason, "won");

  const wrong = play({ game: "ring", pass: 2000, first: 0.35, keys: ["W", "A"] });
  wrong.run(5000, middle);
  wrong.tap(wrong.view().key === "W" ? "A" : "W");
  assert.equal(wrong.over.reason, "lost");

  const late = play({ game: "ring", pass: 2000, first: 0.35, keys: ["W"] });
  late.run(5000);
  assert.equal(late.over.reason, "lost");
});

test("hold: let go inside the zone", () => {
  const good = play({ game: "hold", pass: 1500, first: 0.35 });
  good.match.press("E");
  good.run(5000, middle);
  good.match.release("E");
  assert.deepEqual(good.over, { reason: "won", perfect: 1, misses: 0 });

  const long = play({ game: "hold", pass: 1500, first: 0.35 });
  long.match.press("E");
  long.run(5000);
  assert.equal(long.over.reason, "lost");

  const short = play({ game: "hold", pass: 1500, first: 0.35 });
  short.tap();
  assert.equal(short.over, null, "a tap is not a try");
});

test("twobuttons: only in turn, and it runs empty", () => {
  const world = play({ game: "twobuttons", keys: ["A", "D"], power: 10, drain: 10 });
  world.tap("A");
  world.tap("A");
  assert.equal(world.view().fill, 0);
  assert.equal(world.view().key, "D");
  world.tap("D");
  world.run(500);
  assert.ok(world.view().fill < 0.1);
  for (let i = 0; i < 20 && !world.over; i += 1) world.tap(i % 2 ? "D" : "A");
  assert.equal(world.over.reason, "won");
});

test("keys: in order, a mistake keeps the row unless it starts over", () => {
  for (const restart of [false, true]) {
    const world = play({ game: "keys", keys: ["Q", "W"], length: 5, grow: 0, misses: 1, restart });
    const { row } = world.view();
    world.tap(row[0]);
    world.tap(row[1] === "Q" ? "W" : "Q");
    world.run(400);
    assert.equal(world.view().at, restart ? 0 : 1);
    for (const key of world.view().row.slice(world.view().at)) world.tap(key);
    assert.deepEqual(world.over, { reason: "won", perfect: 0, misses: 1 });
  }
});

test("a key that is not of the game is no mistake, and a held one counts once", () => {
  const world = play({ game: "keys", keys: ["Q"], length: 3 });
  world.tap("Z");
  world.match.press("Q");
  world.match.press("Q");
  assert.equal(world.view().at, 1);
  assert.equal(world.over, null);
});

test("memory: shows the row, then waits for it", () => {
  const world = play({ game: "memory", keys: ["UP", "DOWN"], length: 4, grow: 1, show: 400, rounds: 2 });
  for (const length of [4, 5]) {
    const seen = [];
    let before = null;
    world.run(9000, (view) => {
      if (view.phase === "play" && view.watching && view.lit && !before) seen.push(view.lit);
      before = view.watching ? view.lit : null;
      return view.phase === "play" && !view.watching;
    });
    assert.equal(seen.length, length);
    for (const key of seen) world.tap(key);
    world.run(320);
  }
  assert.equal(world.over.reason, "won");
});

test("code: every digit on the one above it", () => {
  const world = play({ game: "code", pass: 280, length: 3, misses: 1 });
  world.tap();
  assert.equal(world.view().misses, 1);
  for (let i = 0; i < 3; i += 1) {
    assert.ok(world.run(9000, (view) => view.phase === "play" && view.digit === view.target[view.at]));
    world.tap();
  }
  assert.equal(world.over.reason, "won");
});

test("balance: falls by itself and can be held by hand", () => {
  for (let seed = 1; seed <= 20; seed += 1) {
    const alone = play({ game: "balance", keys: ["A", "D"], zone: 34, hold: 6000, pull: 1 }, seed);
    alone.run(15000);
    assert.equal(alone.over.reason, "lost", `seed ${seed} alone`);

    const world = play({ game: "balance", keys: ["A", "D"], zone: 34, hold: 6000, pull: 1 }, seed);
    // Somebody who looks four times a second
    while (!world.over && world.now < 20000) {
      const { at } = world.view();
      world.match.release("A");
      world.match.release("D");
      if (at > 0.08) world.match.press("A");
      if (at < -0.08) world.match.press("D");
      world.run(120);
      world.match.release("A");
      world.match.release("D");
      world.run(100);
    }
    assert.equal(world.over?.reason, "won", `seed ${seed} by hand`);
  }
});

test("nobody wins by doing nothing, however easy it is", () => {
  const easy = {
    balance: { keys: ["A", "D"], zone: 47.6, hold: 6000, pull: 1, speed: 0.75, time: 42000 },
    weld: { keys: ["W", "S"], zone: 30.8, hold: 8000, slack: 1800, speed: 0.75, time: 56000 },
    align: { keys: ["A", "D"], zone: 36.4, perfect: 30, hold: 900, pull: 1, speed: 0.75, time: 0 },
  };
  for (const [game, note] of Object.entries(easy)) {
    for (let seed = 1; seed <= 150; seed += 1) {
      const world = play({ ...note, game, misses: 3 }, seed);
      world.run(60000);
      assert.notEqual(world.over?.reason, "won", `${game} seed ${seed}`);
    }
  }
});

test("pulse: no beat is lost without a mistake", () => {
  for (const zone of [11, 36]) {
    const world = play({ game: "pulse", pass: 500, length: 6, zone, gap: 0.22, misses: 5, time: 0 });
    for (let i = 0; i < 400 && !world.over; i += 1) world.match.tick((world.now += 100));
    assert.equal(world.over?.reason, "lost", `zone ${zone}`);
  }
});

test("pulse: every beat on the mark, one that passes is a mistake and comes again", () => {
  const world = play({ game: "pulse", pass: 2600, length: 5, zone: 12, gap: 0.22, misses: 1 });
  world.run(9000, (view) => view.misses === 1);
  let hits = 0;
  while (!world.over && world.run(9000, (view) => view.phase === "play" && view.beats.some((beat) => !beat.good && !beat.gone && Math.abs(beat.at - 0.2) < 0.02))) {
    world.tap();
    hits += 1;
  }
  assert.equal(hits, 5);
  assert.equal(world.over.reason, "won");
});

test("stack: what hangs over is cut off, next to the tower is a mistake", () => {
  const good = play({ game: "stack", pass: 1500, length: 4 });
  while (!good.over && good.run(9000, (view) => view.phase === "play" && Math.abs(view.at - view.tower.at(-1).from) < 0.015)) good.tap();
  assert.deepEqual(good.over, { reason: "won", perfect: 1, misses: 0 });

  const cut = play({ game: "stack", pass: 1500, length: 4 });
  cut.run(9000, (view) => view.tower[0].from - view.at > 0.08 && view.tower[0].from - view.at < 0.12);
  cut.tap();
  assert.ok(cut.view().wide < 0.35 && cut.view().wide > 0.28);

  const thin = play({ game: "stack", pass: 1500, length: 20 });
  for (let i = 0; i < 40 && thin.view().wide > 0.032 && !thin.over; i += 1) {
    thin.run(9000, (view) => {
      const way = Math.abs(view.at - view.tower.at(-1).from);
      return way > 0.021 && way < Math.min(0.06, Math.max(0.03, view.wide - 0.02));
    });
    thin.tap();
  }
  assert.ok(!thin.over);
  const { wide } = thin.view();
  thin.run(9000, (view) => Math.abs(view.at - view.tower.at(-1).from) > 0.012 && Math.abs(view.at - view.tower.at(-1).from) < 0.02);
  thin.tap();
  assert.equal(thin.view().wide, wide, "nearly exact is exact on a thin tower too");

  const off = play({ game: "stack", pass: 1500, length: 9, misses: 0 });
  for (let i = 0; i < 9 && !off.over; i += 1) {
    off.run(9000, (view) => view.at < 0.01 || view.at + view.wide > 0.99);
    off.tap();
  }
  assert.equal(off.over.reason, "lost");
});

const steer = (world, keys, wish) => {
  while (!world.over && world.now < 60000) {
    const want = wish(world.view());
    for (const key of keys) if (key !== want) world.match.release(key);
    if (want) world.match.press(want);
    world.run(60);
  }
};

test("stack: tells what the last crate lost and how high it was", () => {
  const cut = play({ game: "stack", pass: 1500, length: 4 });
  assert.equal(cut.view().cut, null);
  const base = cut.view().tower[0];
  assert.ok(cut.run(5000, (view) => view.at > base.from + 0.05 && view.at < base.from + 0.15));
  const { at, wide } = cut.view();
  cut.tap();
  const lost = cut.view().cut;
  assert.equal(lost.left, false);
  assert.equal(lost.level, 2);
  assert.ok(Math.abs(lost.from - (base.from + base.size)) < 1e-9 && Math.abs(lost.size - (at - base.from)) < 1e-9);
  assert.ok(Math.abs(cut.view().tower[1].size + lost.size - wide) < 1e-9, "nothing goes missing");
  assert.ok(cut.run(5000, (view) => Math.abs(view.at - view.tower[1].from) < 0.008));
  cut.tap();
  assert.equal(cut.view().cut, null, "an exact one loses nothing");
});

test("weld: can be followed by hand, and is lost without", () => {
  for (let seed = 1; seed <= 20; seed += 1) {
    const note = { game: "weld", keys: ["W", "S"], zone: 22, hold: 8000, slack: 1800, time: 40000 };
    const world = play(note, seed);
    steer(world, note.keys, ({ at, line }) => (line[8] < at - 0.03 ? "W" : line[8] > at + 0.03 ? "S" : null));
    assert.equal(world.over.reason, "won", `seed ${seed}`);
    const alone = play(note, seed);
    alone.run(60000);
    assert.notEqual(alone.over.reason, "won", `seed ${seed} alone`);
  }
});

test("align: locks after a while in the sector", () => {
  for (let seed = 1; seed <= 20; seed += 1) {
    const note = { game: "align", keys: ["A", "D"], zone: 26, perfect: 30, hold: 900, pull: 1, rounds: 3, time: 25000 };
    const world = play(note, seed);
    steer(world, note.keys, ({ at, goal }) => {
      const way = ((goal - at + 540) % 360) - 180;
      return Math.abs(way) < 9 ? null : way < 0 ? "A" : "D";
    });
    assert.equal(world.over.reason, "won", `seed ${seed}`);
  }
});

test("pressure: a tank bursts, too early is a mistake, and it can be held", () => {
  const note = { game: "pressure", keys: ["1", "2", "3", "4"], length: 4, power: 55, hold: 14000, time: 40000 };
  const alone = play(note);
  alone.run(20000);
  assert.equal(alone.over.reason, "lost");
  const early = play({ ...note, length: 2 });
  early.view().tanks.some((tank) => tank.fill < 0.35 && (early.tap(tank.key), true));
  assert.equal(early.over.reason, "lost");
  const good = play(note);
  while (!good.over) {
    const full = good.view().tanks.find((tank) => tank.fill > 0.7);
    if (full) good.tap(full.key);
    good.run(150);
  }
  assert.equal(good.over.reason, "won");
});

test("route: never solved at the start and always solvable", () => {
  for (let seed = 1; seed <= 200; seed += 1) {
    const size = 3 + (seed % 4);
    const world = play({ game: "route", keys: ["W", "A", "S", "D", "SPACE"], grid: size, time: 0 }, seed);
    assert.equal(world.view().out, false);
    // Looks for the way through that the kinds of the tiles allow
    const { tiles, entry, exit } = world.view();
    const straight = (tile) => tile === 5 || tile === 10;
    const seen = new Set();
    const find = (x, y, from) => {
      if (x === size) return y === exit && from === 8 ? [] : null;
      if (x < 0 || y < 0 || y >= size || seen.has(y * size + x)) return null;
      seen.add(y * size + x);
      const outs = straight(tiles[y * size + x]) ? [{ 1: 4, 2: 8, 4: 1, 8: 2 }[from]] : from === 1 || from === 4 ? [2, 8] : [1, 4];
      for (const out of outs) {
        const [dx, dy, next] = { 1: [0, -1, 4], 2: [1, 0, 8], 4: [0, 1, 1], 8: [-1, 0, 2] }[out];
        const rest = find(x + dx, y + dy, next);
        if (rest) return [[y * size + x, from | out], ...rest];
      }
      seen.delete(y * size + x);
      return null;
    };
    const way = find(0, entry, 8);
    assert.ok(way, `seed ${seed}`);
    for (const [place, want] of way) for (let i = 0; i < 4 && !world.over && world.view().tiles[place] !== want; i += 1) world.match.click(place);
    assert.equal(world.over?.reason, "won", `seed ${seed}`);
  }
});

test("route: the keys move and turn", () => {
  const world = play({ game: "route", keys: ["W", "A", "S", "D", "SPACE"], grid: 4 });
  const { at, entry } = world.view();
  assert.equal(at, entry * 4);
  world.tap("D");
  world.tap("A");
  world.tap("A");
  assert.equal(world.view().at, at);
  const before = world.view().tiles[at];
  world.tap("SPACE");
  assert.notEqual(world.view().tiles[at], before);
});

test("wires: by key or mouse, a wrong end is a mistake", () => {
  const world = play({ game: "wires", keys: ["1", "2", "3", "4"], length: 4, misses: 1 });
  const { left, right } = world.view();
  world.tap(String(right.findIndex((kind) => kind !== left[0]) + 1));
  assert.equal(world.view().misses, 1);
  world.run(400);
  world.match.click({ side: "left", kind: left[2] });
  world.match.click({ side: "right", kind: left[2] });
  assert.equal(world.view().at, left[0]);
  world.match.click({ side: "right", kind: left[2] });
  assert.equal(world.over, null, "an end that is taken does nothing");
  for (const kind of [left[0], left[1], left[3]]) world.tap(String(right.indexOf(kind) + 1));
  assert.equal(world.over.reason, "won");
});

test("targets: the click has to be in time and on it", () => {
  const good = play({ game: "targets", keys: [], length: 5, show: 1200, zone: 20 });
  for (let i = 0; i < 5; i += 1) good.match.click(good.view().target.id);
  assert.equal(good.over.reason, "won");
  const late = play({ game: "targets", keys: [], length: 5, show: 1200, zone: 20 });
  late.run(3000);
  assert.equal(late.over.reason, "lost");
  const beside = play({ game: "targets", keys: [], length: 5, show: 1200, zone: 20 });
  beside.match.click(null);
  assert.equal(beside.over.reason, "lost");
});

test("targets: the last one stays known with its answer", () => {
  const world = play({ game: "targets", keys: [], length: 5, show: 1200, zone: 20, misses: 2 });
  assert.equal(world.view().last, null);
  const first = world.view().target;
  world.match.click(first.id);
  assert.deepEqual([world.view().last.id, world.view().last.good], [first.id, true]);
  const second = world.view().target;
  world.run(1300, (view) => view.mark === "miss");
  assert.deepEqual([world.view().last.id, world.view().last.good], [second.id, false]);
});

const LOCK = { keys: ["A", "D", "W"], pass: 1600, zone: 14, length: 5 };

// Lifts the pin that is picked until ready says so
function lift(world, until) {
  world.match.press("W");
  world.run(3000, until);
  world.match.release("W");
  world.run(20);
}

test("pins: let go on the line sets a pin, too short only drops it and too far breaks the pick", () => {
  const good = play({ game: "pins", ...LOCK });
  for (let i = 0; i < 5; i += 1) lift(good, (view) => view.ready);
  assert.deepEqual(good.over, { reason: "won", perfect: 1, misses: 0 });

  const world = play({ game: "pins", ...LOCK, misses: 1 });
  lift(world, (view) => view.lift > 0.1);
  assert.deepEqual([world.view().misses, world.view().row[0].set, world.view().lift], [0, false, 0]);
  lift(world, (view) => view.ready);
  assert.deepEqual([world.view().row[0].set, world.view().at], [true, 1]);
  world.tap("A");
  assert.equal(world.view().at, 1, "a pin that is set can not be picked");
  world.tap("D");
  assert.equal(world.view().at, 2);
  lift(world, (view) => view.phase !== "play");
  assert.deepEqual([world.view().misses, world.view().broken, world.view().row[0].set], [1, true, true]);
  world.run(1000, (view) => view.phase === "play");
  for (let i = 0; i < 4; i += 1) lift(world, (view) => view.ready);
  assert.deepEqual(world.over, { reason: "won", perfect: 0, misses: 1 });
});

test("tension: turns all the way only on the right angle, the pick breaks anywhere else", () => {
  const note = { game: "tension", keys: ["D"], pass: 900, zone: 8, slack: 800 };
  // Turns a little at every angle and stays where it turns the furthest
  const good = play(note);
  for (let angle = -90; angle <= 90 && !good.over; angle += 6) {
    good.match.aim(angle);
    good.match.press("D");
    good.run(1200, (view) => view.stuck);
    good.match.release("D");
    good.run(400);
  }
  assert.equal(good.over?.reason, "won");

  const bad = play({ ...note, misses: 1 });
  bad.match.press("D");
  bad.run(5000, (view) => view.strain > 0.5);
  assert.ok(bad.view().stuck && bad.view().turn < 1);
  bad.run(9000);
  assert.deepEqual(bad.over, { reason: "lost", perfect: 0, misses: 2 });

  const early = createMatch({ ...BASE, ...note }, 0, {});
  early.aim(40);
  assert.equal(early.view().aim, 40, "the hand moves before the game begins");
  early.aim(NaN);
  assert.equal(early.view().aim, 40);
});

test("dial: turning back on the number sets it, anywhere else is a mistake", () => {
  const note = { game: "dial", keys: ["A", "D"], pass: 5200, zone: 4, length: 3 };
  const good = play(note);
  good.match.press("D");
  for (const key of ["A", "D", "A"]) {
    assert.ok(good.run(9000, (view) => view.near(view.at) > 0.85));
    const from = good.view().key;
    good.match.press(key);
    good.match.release(from);
  }
  assert.deepEqual(good.over, { reason: "won", perfect: 1, misses: 0 });

  const bad = play(note);
  bad.tap("A");
  assert.equal(bad.over.reason, "lost");
});

test("drill: gets through with rests, a bit without one breaks and a held key does not start the next", () => {
  const note = { game: "drill", keys: ["W"], hold: 9000, power: 26, drain: 45, length: 3, time: 60000 };
  const good = play(note);
  while (!good.over) {
    good.match.press("W");
    good.run(9000, (view) => view.heat > 0.8);
    good.match.release("W");
    good.run(5000, (view) => view.heat === 0);
  }
  assert.deepEqual(good.over, { reason: "won", perfect: 1, misses: 0 });

  const bad = play({ ...note, misses: 1 });
  bad.match.press("W");
  bad.run(9000, (view) => view.phase === "pause");
  const { depth } = bad.view();
  assert.ok(depth > 0.2 && depth < 0.7);
  bad.run(5000);
  assert.deepEqual([bad.view().depth, bad.view().drilling], [depth, false]);
  bad.match.release("W");
  bad.run(20);
  bad.match.press("W");
  bad.run(9000);
  assert.deepEqual(bad.over, { reason: "lost", perfect: 0, misses: 2 });
});

const LIST = ["CABLE", "TABLE", "CARGO", "CHAIN", "CHAIR", "CLOCK", "CRANE", "CRATE"];
test("terminal: a wrong word tells how many letters are in place, and the clues lead to the right one", () => {
  const world = play({ game: "terminal", keys: ["W", "S", "E"], words: LIST, choices: 8, misses: 7 });
  assert.deepEqual([...world.view().words].sort(), [...LIST].sort());
  const same = (a, b) => [...a].filter((letter, i) => letter === b[i]).length;
  while (!world.over) {
    const { words, tried } = world.view();
    const goal = words.findIndex((word) => tried.every((one) => same(one.word, word) === one.same));
    assert.ok(goal >= 0);
    for (let i = 0; i < 9 && world.view().at !== goal; i += 1) world.tap(world.view().at < goal ? "S" : "W");
    world.tap("E");
    world.run(1000, (view) => view.phase === "play");
  }
  assert.equal(world.over.reason, "won");
  assert.ok(world.over.misses < 5);
});

test("breach: a row and a column in turn, only the wanted codes and only where it goes on", () => {
  // The codes of a way that works, found by trying like a player would
  const solve = ({ size, codes, wanted, path }) => {
    const walk = (taken) => {
      if (taken.length === wanted.length) return taken;
      const last = taken.at(-1);
      for (let i = 0; i < codes.length; i += 1) {
        const open = last === undefined ? i < size : taken.length % 2 ? i % size === last % size : Math.floor(i / size) === Math.floor(last / size);
        if (!open || taken.includes(i) || codes[i] !== wanted[taken.length]) continue;
        const whole = walk([...taken, i]);
        if (whole) return whole;
      }
      return null;
    };
    return walk(path);
  };
  for (let grid = 3; grid <= 6; grid += 1) {
    for (let seed = 1; seed < 30; seed += 1) {
      const world = play({ game: "breach", keys: ["W", "A", "S", "D", "SPACE"], grid, length: grid + 2 }, seed);
      const way = solve(world.view());
      assert.equal(way?.length, grid + 2);
      way.forEach((place, i) => {
        if (seed % 2) return world.match.click(place);
        for (let k = 0; k < 9 && world.view().at !== place; k += 1) world.tap(i % 2 ? (world.view().at < place ? "S" : "W") : world.view().at < place ? "D" : "A");
        world.tap("SPACE");
      });
      assert.deepEqual(world.over, { reason: "won", perfect: 1, misses: 0 });
    }
  }
  let ends = 0;
  for (let seed = 1; seed < 60; seed += 1) {
    const world = play({ game: "breach", keys: ["W", "A", "S", "D", "SPACE"], grid: 4, length: 5 }, seed);
    const view = world.view();
    const dead = view.line.find((place) => view.codes[place] === view.wanted[0] && !solve({ ...view, path: [place] }));
    if (dead === undefined) continue;
    ends += 1;
    world.match.click(dead);
    assert.equal(world.over?.reason, "lost", "a way without an end is a mistake at once");
  }
  assert.ok(ends > 0);
  const bad = play({ game: "breach", keys: ["W", "A", "S", "D", "SPACE"], grid: 5, length: 4 });
  const { codes, wanted } = bad.view();
  bad.match.click(24);
  assert.equal(bad.view().misses, 0, "a code outside the lit line does nothing");
  bad.match.click(codes.findIndex((code) => code !== wanted[0]));
  assert.equal(bad.over.reason, "lost");
});

test("signal: both waves have to stay together", () => {
  const world = play({ game: "signal", keys: ["A", "D", "W", "S"], zone: 12, hold: 900, pull: 0.5, rounds: 2, time: 60000 });
  const steer = (more, less, off) => {
    world.match[off > 0.02 ? "press" : "release"](more);
    world.match[off < -0.02 ? "press" : "release"](less);
  };
  world.run(50000, (view) => {
    steer("D", "A", view.goal.pitch - view.pitch);
    steer("W", "S", view.goal.power - view.power);
    return false;
  });
  assert.deepEqual(world.over, { reason: "won", perfect: 0, misses: 0 });
});

test("print: a slice locks when it is let go in the right place, and only then", () => {
  const world = play({ game: "print", keys: ["A", "D"], pass: 1600, zone: 12, length: 4 });
  const key = () => (world.view().slices[world.view().at] > 0 ? "A" : "D");
  const first = key();
  world.match.press(first);
  world.run(50);
  world.match.release(first);
  assert.equal(world.view().at, 0);
  for (let i = 0; i < 4; i += 1) {
    const way = key();
    world.match.press(way);
    assert.ok(world.run(4000, (view) => view.near));
    world.match.release(way);
  }
  assert.deepEqual(world.over, { reason: "won", perfect: 0, misses: 0 });
});

test("the new games begin with any chance there is and at the edge of their numbers", () => {
  for (const chance of [0, 0.5, 0.999999]) {
    for (const note of [
      { game: "tension", keys: ["D"], pass: 900, zone: 30, slack: 200 },
      { game: "signal", keys: ["A", "D", "W", "S"], zone: 30, hold: 500, pull: 4 },
      { game: "pins", keys: ["A", "D", "W"], pass: 1600, zone: 30, length: 1 },
      { game: "print", keys: ["A", "D"], pass: 1600, zone: 30, length: 8 },
      { game: "dial", keys: ["A", "D"], pass: 5200, zone: 10, length: 6 },
      { game: "drill", keys: ["W"], hold: 500, power: 100, drain: 0, length: 5 },
      { game: "breach", keys: ["W", "A", "S", "D", "SPACE"], grid: 3, length: 1 },
      { game: "terminal", keys: ["W", "S", "E"], words: ["ABC", "ABD"], choices: 2 },
    ]) {
      const match = createMatch({ ...BASE, ...note }, 0, { random: () => chance });
      for (let now = 0; now < 1000; now += 50) match.tick(now);
      assert.equal(match.view().phase, "play", note.game);
    }
  }
});

test("every game has a scene, and a stage of its own or its scene on the card", () => {
  const names = (file, list) => readFileSync(new URL(file, import.meta.url), "utf8").match(new RegExp(`${list} = \\{([^}]*)\\}`))[1].match(/\w+(?=:|,)/g).map((name) => name.toLowerCase());
  const games = Object.keys(GAMES).sort();
  assert.deepEqual([...new Set(names("../src/components/scenes/index.js", "SCENES"))].sort(), games);
  const stages = [...new Set(names("../src/components/stages/index.js", "STAGES"))];
  assert.ok(stages.length > 0 && stages.every((name) => games.includes(name)));
});

test("a scene only draws what its game tells", () => {
  const files = readFileSync(new URL("../src/components/scenes/index.js", import.meta.url), "utf8");
  for (const [game, make] of Object.entries(GAMES)) {
    const file = files.match(new RegExp(`^  ${game}: (\\w+),`, "m"))[1];
    const source = readFileSync(new URL(`../src/components/scenes/${file}.svelte`, import.meta.url), "utf8");
    const world = play({ game, pass: 1000, first: 0.35, gap: 0.22, length: 4, show: 500, hold: 2000, pull: 1, power: 10, drain: 10, grid: 4, slack: 900, words: LIST, choices: 4, keys: ["1", "2", "3", "4", "5"] });
    const told = Object.keys(world.view());
    const asked = [...new Set([...source.matchAll(/\bview\.(\w+)/g)].map((found) => found[1]))];
    assert.ok(typeof make === "function" && asked.length > 0);
    assert.deepEqual(asked.filter((name) => !told.includes(name)), [], game);
  }
});

test("less motion: no rule of a scene is stronger, and what flies away is gone", () => {
  const css = readFileSync(new URL("../src/styles/scenes.css", import.meta.url), "utf8");
  const [moving, still] = css.split("@media (prefers-reduced-motion: reduce)");
  assert.match(still, /\.scene :not\(\.clock\) > \*[^{]*\{ animation: none !important; transition: none !important; \}/);
  for (const [, name, body] of moving.matchAll(/@keyframes (\w+) \{([\s\S]*?)\n\}/g)) {
    if (!/(?:to|100%) \{[^}]*opacity: 0;/.test(body)) continue;
    const who = moving.match(new RegExp(`\\.scene (\\.\\w+) \\{[^}]*animation: ${name} `))[1];
    assert.match(still, new RegExp(`\\${who}\\b[^{]*\\{ opacity: 0; \\}`), name);
  }
});

test("the time runs out, also while the window was asleep", () => {
  const world = play({ game: "code", pass: 280, length: 3, time: 3000 });
  world.run(5000);
  assert.equal(world.over.reason, "time");
  assert.equal(world.now, 3500);
  const asleep = play({ game: "ring", pass: 2000, first: 0.35 });
  asleep.match.tick(90000);
  assert.equal(asleep.over.reason, "time");
});

test("giving up ends it once", () => {
  const world = play({ game: "bar", pass: 1300 });
  world.match.cancel();
  world.match.cancel();
  world.tap();
  assert.deepEqual(world.over, { reason: "cancel", perfect: 0, misses: 0 });
});

test("sounds: a step, a hit and a mistake, the end has its own", () => {
  const world = play({ game: "keys", keys: ["Q", "W"], length: 2, grow: 0, rounds: 2, misses: 1 });
  const { row } = world.view();
  world.tap(row[0]);
  world.tap(row[1]);
  world.run(320);
  world.tap(world.view().row[0] === "Q" ? "W" : "Q");
  assert.deepEqual(world.sounds, ["step", "hit", "miss"]);
});

test("keys are told by their place on the keyboard", () => {
  assert.deepEqual(["KeyE", "Digit4", "Numpad4", "ArrowUp", "Space", "ShiftLeft", "F5"].map(nameOf), ["E", "4", "4", "UP", "SPACE", "SHIFT", null]);
});
