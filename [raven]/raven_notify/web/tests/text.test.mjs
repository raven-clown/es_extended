import { test } from "node:test";
import assert from "node:assert/strict";
import { parse } from "../src/lib/text.js";

const plain = (text) => parse(text).map((p) => p.text).join("");

test("colour codes become colours", () => {
  assert.deepEqual(parse("You ~r~lost~s~ it"), [
    { text: "You ", color: null, bold: false },
    { text: "lost", color: "danger", bold: false },
    { text: " it", color: null, bold: false },
  ]);
});

test("line breaks and bold in either style", () => {
  assert.equal(plain("a~n~b<br>c<br/>d\ne"), "a\nb\nc\nd\ne");
  assert.deepEqual(parse("<b>x</b>y").map((p) => p.bold), [true, false]);
  assert.deepEqual(parse("~h~x~h~y").map((p) => p.bold), [true, false]);
});

test("anything else stays text", () => {
  for (const text of ["<img src=x onerror=alert(1)>", "<script>x</script>", "5 < 6 and ~50~ a ~z~", "ภาษาไทย"]) {
    assert.equal(plain(text), text);
  }
});

test("game buttons and blips are left out, empty is empty", () => {
  assert.equal(plain("Press ~INPUT_CONTEXT~ now ~BLIP_1~"), "Press  now ");
  assert.deepEqual([parse(""), parse(null)], [[], []]);
});
