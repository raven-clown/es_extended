import assert from "node:assert/strict";
import { test } from "node:test";
import { litOf, partsOf } from "../src/lib/colors.js";

test("the light letters follow the accent of the config", () => {
  assert.deepEqual(partsOf("rgb(255, 179, 64)"), [255, 179, 64]);
  assert.deepEqual(partsOf("rgba(255, 179, 64, 0.5)"), [255, 179, 64]);
  assert.equal(partsOf(""), null);
  assert.equal(litOf([255, 179, 64]), "rgb(255, 222, 171)");
});
