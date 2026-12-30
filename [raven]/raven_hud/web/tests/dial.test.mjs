import assert from "node:assert/strict";
import { test } from "node:test";
import { arc, light, nearest, part, stepOf, ticks } from "../src/lib/dial.js";

test("a dial is filled by the share of its value and never beyond its end", () => {
  assert.equal(part(140, 280), 0.5);
  assert.equal(part(400, 280), 1);
  assert.equal(part(-3, 280), 0);
  assert.equal(part(undefined, 280), 0);
  assert.equal(part(50, 0), 0);
});

test("the numbers of a dial stay apart whatever its top is", () => {
  for (const top of [40, 100, 119, 120, 160, 280, 400, 440, 441, 880, 1000, 2000]) {
    const step = stepOf(top);
    assert.ok(top / step <= 11, `${top} has ${top / step} numbers`);
    assert.ok(top / step >= 2, `${top} has ${top / step} numbers`);
  }
  assert.equal(stepOf(280), 40);
  assert.equal(stepOf(400), 40);
});

test("the large lines carry the numbers, the ones that are skipped do not", () => {
  const list = ticks({ center: 58, radius: 50, from: -90, sweep: 324, top: 9, step: 1, small: 0.5, inset: 17, skip: [4, 5, 6] });
  assert.equal(list.length, 19);
  assert.deepEqual(
    list.filter((one) => one.x !== undefined).map((one) => one.value),
    [0, 1, 2, 3, 7, 8, 9],
  );
  assert.equal(list.filter((one) => one.large).length, 10);
});

test("the last number is there although the steps are not whole", () => {
  const list = ticks({ center: 0, radius: 10, from: 0, sweep: 90, top: 1.2, step: 0.4, small: 0.1 });
  assert.equal(list.length, 13);
  assert.equal(list.filter((one) => one.large).length, 4);
});

test("an arc goes the way of its sweep, and a whole circle is still drawn", () => {
  assert.equal(arc(10, 5, 0, 90), "M15 10A5 5 0 0 1 10 15");
  assert.equal(arc(10, 5, 90, -90), "M10 15A5 5 0 0 0 15 10");
  const [start, end] = arc(10, 5, 90, 360).split("A5 5 0 1 1 ");
  assert.notEqual(start.slice(1), end);
});

test("the light ends where the needle is", () => {
  const { x1, y1, y2 } = light(0, 10, 180, 90);
  assert.deepEqual([x1, y1, y2], [-10, 0, -10]);
});

test("a compass turns the short way over north", () => {
  assert.equal(nearest(350, 10), 370);
  assert.equal(nearest(370, 350), 350);
  assert.equal(nearest(10, 350), -10);
  assert.equal(nearest(-10, 5), 5);
  let at = 0;
  for (let i = 0; i <= 720; i += 7) at = nearest(at, i % 360);
  assert.ok(Math.abs(at - 714) < 1e-9);
});
