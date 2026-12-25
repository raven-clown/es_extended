import assert from "node:assert/strict";
import { test } from "node:test";
import { letterSize, lettersOf, logoOf } from "../src/lib/badge.js";
import { cut, pieces } from "../src/lib/clash.js";
import { light, pair, rgb } from "../src/lib/shade.js";
import { clock, fill, kda, length, num } from "../src/lib/text.js";

const area = (shape) => Math.abs(shape.reduce((sum, [x, y], i) => sum + x * shape[(i + 1) % shape.length][1] - shape[(i + 1) % shape.length][0] * y, 0)) / 2;
const USUAL = ["#0aaffb", "#f0924a"];

test("numbers and texts are written the way people read them", () => {
  assert.deepEqual([clock(0), clock(9), clock(84), clock(-3), clock("x")], ["0:00", "0:09", "1:24", "0:00", "0:00"]);
  assert.deepEqual([num(1240), num(undefined), num(3.9)], ["1,240", "0", "3"]);
  assert.equal(fill("%d%% of %s, %02d", 40, "A%s", 7), "40% of A%s, 07");
  const L = { none: "None", seconds: "%d s", minutes: "%d min", minutes_seconds: "%d:%02d min" };
  assert.deepEqual([length(0, L), length(45, L), length(60, L), length(95, L)], ["None", "45 s", "1 min", "1:35 min"]);
  assert.deepEqual([kda({ kills: 7, deaths: 0, assists: 1 }), kda({ kills: 3, deaths: 2, assists: 0 })], ["8.0", "1.5"]);
});

test("both sides can be seen and told apart, whatever colours the gangs took", () => {
  const far = (a, b) => Math.hypot(...a.raw.map((v, i) => v - b.raw[i]));
  for (const colors of [["#000000", "#000000"], ["#ffffff", "#ffffff"], ["#0aaffb", "#0aaffb"], ["#f0924a", "#f0924a"], [undefined, undefined], ["red", "#12"], ["#101040", "#401010"], ["#0aaffb", "#19a8f0"]]) {
    const [a, b] = pair(...colors, USUAL);
    assert.ok(far(a, b) >= 90, colors.join(" "));
    for (const side of [a, b]) assert.ok(light(side.raw) > 0.3 && light(side.raw) < 0.9, `${colors.join(" ")} ${side.main}`);
  }
  assert.equal(pair("#2f9fe0", "#d98a35", USUAL)[0].main, "#2f9fe0");
  assert.equal(rgb("#12345"), null);
});

test("a side without a logo has letters", () => {
  assert.deepEqual([lettersOf({ tag: " HBR " }), lettersOf({ name: "velvet row club" }), lettersOf({}), lettersOf(null)], ["HBR", "VR", "", ""]);
  assert.ok(letterSize("HARBOUR") < letterSize("HB"));
  assert.deepEqual([logoOf(undefined), logoOf(""), logoOf(4)], [null, null, null]);
  assert.equal(logoOf("https://cdn.test/a.png"), "https://cdn.test/a.png");
});

test("the pieces of a badge fill it without a gap", () => {
  let value = 11;
  const dice = () => (value = (value * 16807) % 2147483647) / 2147483647;
  const all = pieces(34, dice);
  const whole = 1.12 * 1.12;
  assert.ok(all.length > 25);
  assert.ok(Math.abs(all.reduce((sum, shape) => sum + area(shape), 0) - whole) < 1e-6);
  const half = cut([[-1, 1], [-1, -1], [1, -1], [1, 1]], [1, 0], 0);
  assert.equal(area(half), 2);
});
