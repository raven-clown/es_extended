import { test } from "node:test";
import assert from "node:assert/strict";
import { filled } from "../src/lib/bar.js";

test("a bar stands as far in its track as it is filled", () => {
  assert.equal(filled(0), "translateX(-100%)");
  assert.equal(filled(0.5), "translateX(-50%)");
  assert.equal(filled(1), "translateX(0%)");
});

test("too much is a full bar, and nothing to count is an empty one", () => {
  assert.equal(filled(1.4), "translateX(0%)");
  assert.equal(filled(-1), "translateX(-100%)");
  assert.equal(filled(0 / 0), "translateX(-100%)");
});
