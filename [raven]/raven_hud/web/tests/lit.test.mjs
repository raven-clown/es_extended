import assert from "node:assert/strict";
import { test } from "node:test";
import { litFor } from "../src/lib/lit.js";

test("the light letters follow the accent of custom.css", () => {
  assert.equal(litFor(" 255, 179, 64", " #8fdcff"), "rgb(255, 222, 171)");
  assert.equal(litFor("10, 175, 251", "#8fdcff"), null);
  assert.equal(litFor("255, 179, 64", "#ffffff"), null);
});
