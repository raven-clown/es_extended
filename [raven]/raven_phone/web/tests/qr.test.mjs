import { test } from "node:test";
import assert from "node:assert/strict";
import { SIZE, checkOf, dots, encode, frame, path, wordsOf } from "../src/lib/qr.js";

const TEXT = "RAVEN:K7M2PQ9XWZ4D8HTB";

test("the check words are the ones of the standard", () => {
  const data = [16, 32, 12, 86, 97, 128, 236, 17, 236, 17, 236, 17, 236, 17, 236, 17];
  assert.deepEqual(checkOf(data, 10), [165, 36, 212, 193, 237, 54, 199, 135, 44, 85]);
});

test("a code can be read again", () => {
  const g = encode(TEXT);
  const bits = path(frame()).map(([r, c]) => g[r][c] ^ ((r + c) % 2 ? 0 : 1));
  assert.equal(bits.length, 44 * 8 + 7);
  const words = Array.from({ length: 44 }, (_, i) => parseInt(bits.slice(i * 8, i * 8 + 8).join(""), 2));
  assert.deepEqual(words, wordsOf(TEXT));
  const line = words.map((w) => w.toString(2).padStart(8, "0")).join("");
  assert.equal(line.slice(0, 4), "0100");
  const length = parseInt(line.slice(4, 12), 2);
  assert.equal(String.fromCharCode(...Array.from({ length }, (_, i) => parseInt(line.slice(12 + i * 8, 20 + i * 8), 2))), TEXT);
});

test("both copies of the format say medium and the first mask", () => {
  const g = frame();
  const first = [0, 1, 2, 3, 4, 5, 7, 8].map((r) => g[r][8]).concat([7, 5, 4, 3, 2, 1, 0].map((c) => g[8][c]));
  const second = Array.from({ length: 8 }, (_, i) => g[8][SIZE - 1 - i]).concat(Array.from({ length: 7 }, (_, i) => g[SIZE - 7 + i][8]));
  assert.equal(first.join(""), "010010000010101");
  assert.equal(second.join(""), "010010000010101");
  assert.equal(g[SIZE - 8][8], 1);
});

test("the picture in the middle costs less than the code can mend", () => {
  const order = path(frame());
  const hit = new Set(order.flatMap(([r, c], i) => (r >= 10 && r <= 14 && c >= 10 && c <= 14 ? [i >> 3] : [])));
  assert.ok(hit.size <= 8, `${hit.size} words`);
  assert.ok(dots(encode(TEXT)).every(([x, y]) => !(x >= 10 && x <= 14 && y >= 10 && y <= 14)));
});

test("a text that is too long is refused", () => assert.throws(() => encode("x".repeat(27)), RangeError));
