import { test } from "node:test";
import assert from "node:assert/strict";
import {
  affordOf,
  amountOf,
  bestOf,
  billOf,
  drawFrom,
  guaranteeOf,
  hopsOf,
  leftTotal,
  limitsOf,
  lineOf,
  mostOf,
  picturesOf,
  segmentsOf,
  statusOf,
  stripOf,
  summaryOf,
  tornOf,
  wayOf,
  waysOf,
} from "../src/lib/rules.js";
import { fill, percent, short, span } from "../src/lib/format.js";

const item = (id, more = {}) => ({ id, kind: "item", name: `i${id}`, label: `I${id}`, count: 1, rarity: 1, ...more });
const blank = { id: 9, kind: "nothing", label: "No luck", rarity: 1 };
const ready = { chances: [[1, 100]] };
const coin = [{ id: "coin", count: 2 }];

test("amounts read like the inventory", () => {
  assert.equal(amountOf(item(1)), "");
  assert.equal(amountOf(item(1), 3), "x3");
  assert.equal(amountOf(item(1), 1, 5), "x1-5");
  assert.equal(amountOf({ kind: "account", name: "money" }, 250000), "$250K");
  assert.equal(amountOf({ kind: "vehicle", name: "adder" }, 1), "");
});

test("a picture of its own comes before the one of the item", () => {
  assert.deepEqual(picturesOf(item(1, { image: "crown.png" }), "nui://a/img/", ""), ["nui://a/img/crown.png", "nui://a/img/i1.png"]);
  assert.deepEqual(picturesOf(item(1, { image: "https://x/y.png" }), "a", ""), ["https://x/y.png", "a/i1.png"]);
  assert.deepEqual(picturesOf(blank, "a", "b"), []);
});

test("the rarest one is shown and a blank never wins over a prize", () => {
  const rows = [{ prize: { ...blank, rarity: 5 }, count: 1 }, { prize: item(1), count: 1 }, { prize: item(2, { rarity: 4 }), count: 1 }];
  assert.equal(bestOf(rows).prize.id, 2);
  assert.equal(bestOf(rows.slice(0, 2)).prize.id, 1);
  assert.equal(bestOf([]), null);
});

test("the same things are counted together, vehicles by how many", () => {
  const car = { id: 3, kind: "vehicle", name: "adder", label: "Adder", rarity: 5 };
  const rows = summaryOf([
    { prize: item(1), count: 3 },
    { prize: item(1), count: 2, guaranteed: true },
    { prize: car, count: 1 },
    { prize: car, count: 1 },
  ]);
  assert.deepEqual(rows.map((r) => [r.prize.name, r.count, r.times, Boolean(r.guaranteed)]), [["adder", 1, 2, false], ["i1", 5, 1, true]]);
});

test("a limit that is over by now counts as free again", () => {
  const set = { limits: [{ count: 3, per: "player" }] };
  const state = { limits: [{ used: 3, left: 60 }] };
  assert.deepEqual([limitsOf(set, state)[0].left, limitsOf(set, state)[0].wait], [0, 60]);
  assert.equal(limitsOf(set, state, 60)[0].left, 3);
  assert.equal(limitsOf(set, { limits: [{ used: 3, left: -1 }] })[0].over, true);
});

test("the most is what the bag, the limit and the pool allow", () => {
  const set = { most: 10, ways: [coin], limits: [{ count: 4 }], pool: true, prizes: [item(1, { stock: 9 })] };
  assert.equal(affordOf(coin, { coin: 7 }), 3);
  assert.equal(mostOf(set, { limits: [{ used: 0, left: 0 }], left: [[1, 9]] }, { coin: 100 }), 4);
  assert.equal(mostOf(set, { limits: [{ used: 0, left: 0 }], left: [[1, 2]] }, { coin: 100 }), 2);
  assert.equal(mostOf(set, { free: 3 }, {}), 3);
  assert.equal(mostOf({ ...set, ways: [[]], limits: [], pool: null }, {}, {}), 10);
});

test("the button says the first thing that is in the way", () => {
  const set = { kind: "pick", pick: 1, ways: [coin], limits: [], prizes: [item(1)] };
  assert.equal(statusOf(set, { ...ready, waiting: 2 }, {}, []).kind, "waiting");
  assert.equal(statusOf(set, { chances: [] }, {}, []).kind, "sold_out");
  assert.equal(statusOf(set, ready, { coin: 1 }, []).kind, "missing");
  assert.equal(statusOf(set, ready, { coin: 2 }, []).kind, "pick");
  assert.equal(statusOf(set, ready, { coin: 2 }, [1]).kind, "ready");
  assert.equal(statusOf(set, { ...ready, free: 0 }, {}, [1]).kind, "done");
});

test("what was had already counts on its own as points", () => {
  const rows = summaryOf([{ prize: item(1), count: 3 }, { prize: item(1), count: 40, points: "Points" }, { prize: item(1), count: 40, points: "Points" }]);
  assert.deepEqual(rows.map((r) => [r.count, r.points]), [[3, undefined], [80, "Points"]]);
});

test("one way to pay is taken, with what the picks cost and what is off", () => {
  const money = [{ id: "money", count: 100 }];
  const star = [{ id: "star", count: 9 }];
  const set = { most: 10, ways: [coin], limits: [], prizes: [item(1, { ways: [money, star] }), item(2, { ways: [star] }), item(3, { once: true, ways: [money, star, coin] })] };
  const text = (picks, way, off) => billOf(set, picks, way, off)?.map((c) => c.id + c.count).join(" ") ?? null;
  assert.deepEqual([text([1, 2], 1), text([1, 2], 2), text([1, 2], 3), text([3], 3)], ["coin2 money100 star9", "coin2 star18", null, "coin4"]);
  assert.equal(text([1], 2, new Map([[1, 50]])), "coin2 star5");
  assert.deepEqual([waysOf(set, []), waysOf(set, [1]), waysOf(set, [3])], [1, 2, 3]);
  assert.equal(wayOf(set, { coin: 2, star: 20 }, [1], new Map(), 0), 2);
  assert.equal(wayOf(set, { coin: 2, star: 20 }, [1], new Map(), 1), 1);
  assert.equal(wayOf(set, {}, [1], new Map(), 9), 1);
  const rich = { coin: 100, money: 1000, star: 1000 };
  assert.equal(mostOf(set, {}, rich, 0, billOf(set, [3], 1), [3]), 1);
  assert.equal(mostOf(set, { uses: [[1, 4]] }, rich, 0, billOf(set, [1], 1), [1]), 4);
});

test("a way that is there for one pick only is not kept for two", () => {
  const cost = (id) => [{ id, count: 1 }];
  const set = { pick: 2, most: 1, kind: "pick", ways: [[]], prizes: [item(1, { ways: [cost("a"), cost("b"), cost("c")] }), item(2, { ways: [cost("a"), cost("b")] })] };
  assert.equal(wayOf(set, { b: 5 }, [1], new Map(), 3), 3);
  assert.equal(wayOf(set, { b: 5 }, [1, 2], new Map(), 3), 2);
});

test("what can not be bought any more is not ready", () => {
  const set = { kind: "pick", pick: 1, most: 1, ways: [[]], prizes: [item(1), item(2)] };
  assert.deepEqual(statusOf(set, { chances: [[2, 100]] }, {}, [1]), { kind: "gone", place: 1 });
  assert.equal(statusOf(set, { chances: [[2, 100]] }, {}, [2]).kind, "ready");
});

test("the light ends on what was won and does not take forever", () => {
  for (const count of [1, 2, 5, 8, 30, 60, 200]) {
    for (const goal of [0, count - 1]) {
      const path = hopsOf(count, goal);
      assert.equal(path.at(-1), goal);
      assert.ok(path.length <= 50 && path.every((i) => i >= 0 && i < count));
    }
  }
});

test("the guarantee says how many are left", () => {
  assert.deepEqual(guaranteeOf({ guarantee: { after: 10 } }, { points: 9 }), { points: 9, after: 10, left: 1, next: true, choose: false });
  assert.equal(guaranteeOf({ guarantee: { after: 10 } }, { points: 40 }).left, 1);
  assert.equal(guaranteeOf({}, {}), null);
});

test("the strip stops at what was won and never shows what is gone", () => {
  const prizes = [item(1), item(2)];
  const chances = new Map([[1, 100], [2, 0]]);
  const { strip, at } = stripOf(prizes, chances, item(7), { length: 20, tail: 4 });
  assert.equal(strip.length, 25);
  assert.equal(strip[at].id, 7);
  assert.ok(strip.every((p, i) => i === at || p.id === 1));
  assert.equal(drawFrom(prizes, new Map(), () => 0.999).id, 2);
});

test("three of a kind only shows for a prize", () => {
  const prizes = [item(1), item(2), blank];
  assert.deepEqual(lineOf(prizes, prizes[1], 3).map((p) => p.id), [2, 2, 2]);
  for (const at of [0, 0.4, 0.999]) assert.ok(new Set(lineOf(prizes, blank, 3, () => at).map((p) => p.id)).size > 1);
  assert.ok(new Set(lineOf([item(1), blank], blank, 3, () => 0).map((p) => p.id)).size > 1);
  assert.equal(lineOf([blank], blank, 3).length, 3);
});

test("a wheel with few prizes repeats all of them", () => {
  assert.equal(segmentsOf([item(1), item(2), item(3)]).length, 9);
  assert.equal(segmentsOf(Array.from({ length: 12 }, (_, i) => item(i))).length, 12);
  assert.deepEqual(segmentsOf([]), []);
});

test("the board has a hole for every ticket that is gone, the own ones first", () => {
  const torn = tornOf(100, 67, 100);
  assert.equal(torn.filter(Boolean).length, 33);
  assert.deepEqual(torn, tornOf(100, 67, 100));
  const mine = tornOf(100, 67, 100, [4, 5]);
  assert.deepEqual([mine[4], mine[5], mine.filter(Boolean).length], [true, true, 33]);
  assert.equal(tornOf(1000, 1, 100).filter((gone) => !gone).length, 1);
  assert.equal(tornOf(10, 0, 100).every(Boolean), true);
  assert.deepEqual(leftTotal({ pool: true, prizes: [item(1, { stock: 5 }), item(2, { stock: 5 })] }, { left: [[1, 2]] }), { left: 2, of: 10 });
});

test("numbers stay short", () => {
  assert.deepEqual([percent(0.004), percent(0.1), percent(33.333), percent(100)], ["<0.01%", "0.1%", "33.3%", "100%"]);
  assert.deepEqual([short(99999), short(1250000)], ["99,999", "1.2M"]);
  assert.deepEqual([span(59.2), span(3700), span(90000)], ["1m 0s", "1h 1m", "1d 1h"]);
  assert.equal(fill("%s of %d left", 3, 5), "3 of 5 left");
});
