import { test } from "node:test";
import assert from "node:assert/strict";
import { keyText, pressed } from "../src/lib/keys.js";

test("a key is the same place on every keyboard", () => {
  // The key left of X: Z here, Y on a German one, W on a French one
  assert.equal(pressed({ code: "KeyZ", keyCode: 89 }, "Z"), true);
  assert.equal(pressed({ code: "KeyZ", keyCode: 89 }, "Y"), false);
  assert.equal(pressed({ code: "KeyW", keyCode: 90 }, "Z"), false);
  assert.equal(pressed({ code: "KeyG", keyCode: 0 }, "G"), true);
  assert.equal(pressed({ code: "Digit1", keyCode: 49 }, "1"), true);
  assert.equal(pressed({ code: "ArrowUp", keyCode: 38 }, "UP"), true);
});

test("without a place the number of the key counts, and no key is never pressed", () => {
  assert.equal(pressed({ code: "", keyCode: 13 }, "ENTER"), true);
  assert.equal(pressed({ keyCode: 71 }, "G"), true);
  assert.equal(pressed({ code: "KeyG", keyCode: 71 }, false), false);
  assert.deepEqual(["ENTER", "UP", "G"].map(keyText), ["Enter", "↑", "G"]);
});
