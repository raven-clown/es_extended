import assert from "node:assert/strict";
import { test } from "node:test";
import { hms, left, litOf, pictureOf, visible } from "../src/lib/rules.js";

const cards = [{ index: 1 }, { index: 2 }, { index: 3 }];

test("the seconds of a card count down to nothing, also when the page slept", () => {
  assert.equal(left({ seconds: 42 }, 1000, 1000), 42);
  assert.equal(left({ seconds: 42 }, 1000, 3999), 40);
  assert.equal(left({ seconds: 42 }, 1000, 9e6), 0);
  assert.equal(left({ seconds: 0 }, 1000, 5000), 0);
  assert.equal(left(undefined, 0, 0), 0);
});

test("times read the same everywhere", () => {
  assert.equal(hms(4210), "1:10:10");
  assert.equal(hms(3600), "1:00:00");
  assert.equal(hms(62), "1:02");
  assert.equal(hms(9), "0:09");
  assert.equal(hms(-3), "0:00");
});

test("what somebody does not see leaves no card and no empty zone", () => {
  const zones = [{ name: "a", list: cards }, { name: "b", list: [{ index: 4 }] }];
  assert.deepEqual(visible(zones, new Map([[1, {}], [3, {}]])), [{ name: "a", list: [{ index: 1 }, { index: 3 }] }]);
  assert.deepEqual(visible(zones, new Map()), []);
});

test("the lit card is the pointed one, or the first they can go to", () => {
  const states = new Map([[1, { why: "closed" }], [2, {}], [3, {}]]);
  assert.equal(litOf(cards, states, 0), 2);
  assert.equal(litOf(cards, states, 3), 3);
  assert.equal(litOf(cards, states, 9), 2);
  assert.equal(litOf(cards, new Map([[1, { why: "x" }], [2, { why: "x" }], [3, { why: "x" }]]), 0), 0);
});

test("a picture is a name in the folder or an address of its own", () => {
  assert.equal(pictureOf("beach", { path: "nui://raven_travel/images/", ext: ".webp" }), "nui://raven_travel/images/beach.webp");
  assert.equal(pictureOf("my beach", { path: "nui://x", ext: ".png" }), "nui://x/my%20beach.png");
  assert.equal(pictureOf("https://example.com/a.png", {}), "https://example.com/a.png");
  assert.equal(pictureOf("beach", {}), "");
  assert.equal(pictureOf(undefined, { path: "x" }), "");
});
