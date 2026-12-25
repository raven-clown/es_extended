import { test } from "node:test";
import assert from "node:assert/strict";
import { cross, fits, follow, recent, shares, span } from "../src/view.js";

test("the list moves only as far as it has to", () => {
  assert.equal(follow(0, 9, 10, 38), 0);
  assert.equal(follow(0, 10, 10, 38), 1);
  assert.equal(follow(5, 6, 10, 38), 5);
  assert.equal(follow(5, 4, 10, 38), 4);
  assert.equal(follow(0, 37, 10, 38), 28);
  assert.equal(follow(20, 3, 10, 4), 0);
  assert.equal(follow(0, 0, 10, 0), 0);
});

test("only the rows on screen exist, and those that still glide away", () => {
  assert.deepEqual(span([0], 10, 1000), [0, 11]);
  assert.deepEqual(span([500], 10, 1000), [499, 511]);
  assert.deepEqual(span([500, 503], 10, 1000), [499, 514]);
  assert.deepEqual(span([990], 10, 1000), [989, 1000]);
  assert.deepEqual(span([0], 3, 3), [0, 3]);
});

test("a key that is held for long does not keep every row it passed", () => {
  let tops = [{ top: 0 }];
  for (let i = 1; i <= 1000; i++) {
    tops = recent(tops, i, i * 40, 320);
    assert.ok(tops.length <= 9, `${tops.length} at ${i}`);
  }
  assert.equal(tops[tops.length - 1].top, 1000);
  assert.equal(recent(tops, 1000, 1000 * 40 + 400, 320).length, 1);
});

test("a low screen shows fewer rows, but one at least", () => {
  assert.equal(fits(10, 1080, 218, 48), 10);
  assert.equal(fits(10, 600, 218, 48), 7);
  assert.equal(fits(10, 100, 218, 48), 1);
});

test("a column is never too thin and never takes everything", () => {
  assert.deepEqual(shares([10, 200.4, 9000]), [90, 200, 460]);
});

test("two windows touch or not", () => {
  const a = { left: 0, right: 10, top: 0, bottom: 10 };
  assert.equal(cross(a, { left: 9, right: 20, top: 5, bottom: 6 }), true);
  assert.equal(cross(a, { left: 10, right: 20, top: 0, bottom: 10 }), false);
});
