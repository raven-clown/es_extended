import { test } from "node:test";
import assert from "node:assert/strict";
import { createTuner } from "../src/tuner.js";
import { fill, number } from "../src/dom.js";

test("only digits stay in the field", () => {
  const tune = createTuner(1, 999);
  assert.equal(tune.type("1a2 "), "12");
  assert.equal(tune.type("007"), "7");
  assert.equal(tune.type("12345678"), "123456");
  assert.equal(tune.type(""), "");
  assert.equal(tune.value(), null);
});

test("steps stay on the scale, also from an empty field", () => {
  const tune = createTuner(1, 999);
  tune.step(1);
  assert.equal(tune.value(), 1);
  tune.step(-1);
  assert.equal(tune.value(), 1);
  tune.set(998);
  tune.step(10);
  assert.equal(tune.value(), 999);
  tune.type("5000");
  tune.step(-1);
  assert.equal(tune.value(), 999);
});

test("the scale glides the way the number went, never far", () => {
  const tune = createTuner(1, 999);
  tune.set(5);
  assert.equal(tune.shift(), 0);
  tune.step(1);
  assert.equal(tune.shift(), 1);
  tune.set(900);
  assert.equal(tune.shift(), 13);
  tune.set(1);
  assert.equal(tune.shift(), 1);
});

test("texts and numbers of the config", () => {
  assert.equal(fill("%d to %d", 1, 999), "1 to 999");
  assert.equal(fill("CH %s", "$&"), "CH $&");
  assert.equal(fill(undefined, 1), "");
  assert.equal(number(0, 5), 0);
  assert.equal(number("", 5), 5);
  assert.equal(number(null, 5), 5);
});
