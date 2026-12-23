import { test } from "node:test";
import assert from "node:assert/strict";
import { areasOf, kindOf, pictureOf, readSlip } from "../src/lib/slip.js";

test("a text is a link, a gift link or the text of the code", () => {
  assert.equal(kindOf("  ", false), 0);
  assert.equal(kindOf("0041000600000101030140220014", false), 1);
  assert.equal(kindOf(" https://example.com/slip.jpg", false), 2);
  assert.equal(kindOf("https://gift.truemoney.com/campaign/?v=abc", true), 3);
});

test("the whole picture is looked at first, then its parts from the bottom right", () => {
  const areas = areasOf(1000, 1500);
  assert.deepEqual(areas[0], { x: 0, y: 0, w: 1000, h: 1500 });
  assert.equal(areas.length, 7);
  assert.ok(areas[1].x + areas[1].w >= 1000 && areas[1].y + areas[1].h >= 1500);
  assert.ok(areas.every((area) => area.x >= 0 && area.y >= 0));
});

test("only a picture is taken from what was pasted or dropped", () => {
  const file = { type: "image/png" };
  assert.equal(pictureOf({ items: [{ kind: "string", type: "text/plain" }, { kind: "file", type: "image/png", getAsFile: () => file }] }), file);
  assert.equal(pictureOf({ items: [], files: [{ type: "text/plain" }, file] }), file);
  assert.equal(pictureOf(null), null);
});

test("nothing is read from another kind of file", async () => {
  assert.equal(await readSlip(null), null);
  assert.equal(await readSlip({ type: "application/pdf", size: 10 }), null);
  assert.equal(await readSlip({ type: "image/png", size: 13 * 1024 * 1024 }), null);
});
