import assert from "node:assert/strict";
import { test } from "node:test";
import { isLight, litOf, partsOf, read } from "../src/lib/colors.js";

test("the light letters follow the accent of the config", () => {
  assert.deepEqual(partsOf("rgb(255, 179, 64)"), [255, 179, 64]);
  assert.deepEqual(partsOf("rgba(255, 179, 64, 0.5)"), [255, 179, 64]);
  assert.equal(partsOf(""), null);
  assert.equal(litOf([255, 179, 64]), "rgb(255, 222, 171)");
});

test("the icon turns dark on a light color only", () => {
  assert.equal(isLight([236, 238, 243]), true);
  assert.equal(isLight([245, 181, 69]), true);
  assert.equal(isLight([10, 175, 251]), false);
  assert.equal(isLight([255, 93, 93]), false);
});

test("a color of the config is read from what the browser makes of it", () => {
  const known = { "#fb4": "rgb(255, 187, 68)", "#ffb340": "rgb(255, 179, 64)" };
  globalThis.document = {
    createElement: () => ({ style: { set color(value) { this.kept = known[value] ?? ""; }, get color() { return this.kept; } }, remove() {} }),
    body: { append() {} },
  };
  globalThis.getComputedStyle = (node) => ({ color: node.style.color });
  assert.deepEqual(read("#fb4"), [255, 187, 68]);
  assert.deepEqual(read("#ffb340"), [255, 179, 64]);
  assert.equal(read("not a color"), null);
});
