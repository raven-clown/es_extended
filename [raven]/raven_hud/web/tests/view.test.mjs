import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { LINES, SOLID } from "../src/lib/icons.js";
import { deep, rgb, variables } from "../src/lib/look.js";
import { DANGER, WARNING, flatText, gears, has, seatRows, sides, signs, toneOf, tyreTone, wind } from "../src/lib/view.js";

const limits = { health: 25, needs: 20, tyres: 45, low: 30, critical: 15, revs: 7 };
const all = { lamps: true, handbrake: true, lock: true };
const car = { kind: "car", speed: 60, lamp: 2, belt: 1, hand: false, lock: false, tyres: [100, 100, 100, 100] };
const names = (list) => list.map(({ sign, how }) => (how ? `${sign} ${how}` : sign));

const locale = readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8");
const texts = Object.fromEntries([...locale.slice(locale.indexOf("ui = {")).matchAll(/(\w+) = "([^"]*)"/g)].map(([, key, text]) => [key, text]));

test("fuel and engine change their color below the limits", () => {
  assert.equal(toneOf(30, limits), "#ffffff");
  assert.equal(toneOf(29, limits), WARNING);
  assert.equal(toneOf(15, limits), WARNING);
  assert.equal(toneOf(14, limits), DANGER);
});

test("a tyre is orange when it is worn and red when it is flat", () => {
  assert.equal(tyreTone(45, limits), "#dfe8f5");
  assert.equal(tyreTone(44, limits), WARNING);
  assert.equal(tyreTone(0, limits), DANGER);
});

test("the line names the flat tyre, or how many there are", () => {
  assert.equal(flatText([100, 100, 100, 100], texts), "");
  assert.equal(flatText(false, texts), "");
  assert.equal(flatText([100, 38, 71, 0], texts), "Rear right tyre is flat");
  assert.equal(flatText([0, 100, 100, 100], texts), "Front left tyre is flat");
  assert.equal(flatText([0, 100, 0, 0], texts), "3 tyres are flat");
  assert.equal(flatText([0, 100], texts), "Front tyre is flat");
  assert.equal(flatText([100, 0], texts), "Rear tyre is flat");
});

test("the gear stands between the one before and the one after", () => {
  assert.deepEqual(gears(-1, 6), ["", "R", "N"]);
  assert.deepEqual(gears(0, 6), ["R", "N", 1]);
  assert.deepEqual(gears(1, 6), ["N", 1, 2]);
  assert.deepEqual(gears(6, 6), [5, 6, ""]);
  assert.deepEqual(gears(false, 6), ["", "", ""]);
  assert.deepEqual(gears(undefined, 6), ["", "", ""]);
});

test("the signs of a car, with its high beam and its belt", () => {
  const { above, below } = signs(car, all);
  assert.deepEqual(names(above), ["high on", "lamp good", "belt"]);
  assert.deepEqual(names(below), ["brake", "lock"]);
  assert.deepEqual(names(signs({ ...car, lamp: 0, belt: 2 }, all).above), ["high", "lamp", "belt bad slow"]);
  assert.deepEqual(names(signs({ ...car, belt: 0 }, all).above), ["high on", "lamp good"]);
});

test("a flat tyre takes the place of a quiet belt, not of one that warns", () => {
  const flat = { ...car, tyres: [100, 100, 100, 0] };
  assert.deepEqual(names(signs(flat, all).above), ["high on", "lamp good", "tyre bad"]);
  assert.deepEqual(names(signs({ ...flat, belt: 2 }, all).above), ["high on", "lamp good", "tyre bad", "belt bad slow"]);
});

test("the handbrake is a warning while driving", () => {
  assert.deepEqual(names(signs({ ...car, hand: true }, all).below), ["brake bad", "lock"]);
  assert.deepEqual(names(signs({ ...car, hand: true, speed: 0, lock: true }, all).below), ["brake on", "lock on"]);
});

test("a sign that is turned off is gone", () => {
  assert.deepEqual(signs({ ...car, belt: 0 }, {}), { above: [], below: [] });
});

test("bikes, boats and planes only have what they have", () => {
  assert.deepEqual(names(signs({ ...car, kind: "bike", belt: 0, tyres: [100, 100] }, all).above), ["lamp good", "lock"]);
  assert.deepEqual(names(signs({ ...car, kind: "boat", belt: 0, tyres: false }, all).above), ["lamp good"]);
  assert.deepEqual(signs({ ...car, kind: "plane", belt: 0, tyres: false }, all).below, []);
});

test("the middle layout keeps the lights on the left", () => {
  const { left, right } = sides(car, all);
  assert.deepEqual(names(left), ["high on", "lamp good"]);
  assert.deepEqual(names(right), ["belt", "brake", "lock"]);
});

test("every sign has its picture", () => {
  for (const kind of ["car", "bike", "boat", "plane"])
    for (const tyres of [[100, 100], [0, 0]])
      for (const { sign } of Object.values(signs({ ...car, kind, belt: 2, tyres }, all)).flat()) assert.ok(LINES[sign], sign);
  for (const [name, path] of Object.entries({ ...LINES, ...SOLID })) assert.match(path, /^M[\d\s.,a-zA-Z-]+$/, name);
});

test("a mask says which doors", () => {
  assert.deepEqual([0, 1, 2, 3, 4, 5].map((i) => has(0b010001, i)), [true, false, false, false, true, false]);
  assert.equal(has(undefined, 0), false);
});

test("the wind comes from the heading, also right before north", () => {
  assert.deepEqual([0, 44, 46, 180, 270, 359].map((heading) => wind(heading, texts)), ["N", "N", "E", "S", "W", "N"]);
});

test("seats keep the numbers of the game", () => {
  assert.deepEqual(seatRows([2, 1, 0, 0]).map(({ index, x, down }) => [index, x, down]), [
    [-1, 184, 0],
    [0, 240, 0],
    [1, 184, 68],
    [2, 240, 68],
  ]);
  assert.deepEqual(seatRows(undefined), []);
});

test("every seat of a van and a bus has its button, inside the car and next to the others", () => {
  for (const count of [2, 4, 5, 8, 9, 10, 17]) {
    const list = seatRows(Array(count).fill(0));
    assert.equal(list.length, count);
    assert.equal(list.at(-1).index, count - 2);
    for (const one of list) {
      assert.ok(one.x >= 156 && one.x + one.size <= 308, `${count}: ${one.x}`);
      assert.ok(226 + one.down + one.size <= 436, `${count}: ${one.down}`);
      for (const other of list) assert.ok(one === other || Math.abs(one.x - other.x) >= one.size || Math.abs(one.down - other.down) >= one.size);
    }
  }
});

test("the panel only reads what is sent for it, the dials can be turned off", () => {
  const panel = readFileSync(new URL("../src/components/Panel.svelte", import.meta.url), "utf8");
  assert.doesNotMatch(panel, /\bcar\.|features\.dials/);
  const sent = readFileSync(new URL("../../client/panel.lua", import.meta.url), "utf8");
  for (const [, name] of panel.matchAll(/panel\.(\w+)/g)) assert.match(sent, new RegExp(`\\b${name} = `), name);
});

test("the config dresses the page, and a color as delivered stays with custom.css", () => {
  const place = { left: 30, right: 30, bottom: 30, scale: 1 };
  const look = { scale: 1.2, status: place, chips: place, corner: place, middle: place, panel: place, colors: { accent: "#0AAFFB", danger: "#ff0000", warning: "nonsense", good: "#7fe0a4" } };
  const set = variables(look);
  assert.equal(set["--scale"], 1.2);
  assert.equal(set["--red-rgb"], "255, 0, 0");
  assert.equal("--accent-rgb" in set || "--warn-rgb" in set || "--good-rgb" in set, false);
  assert.equal(rgb("#0aaffb"), "10, 175, 251");
  assert.equal(deep(" 100, 200, 50"), "62, 124, 31");
});

test("every text the page asks for is in the locale", () => {
  const src = ["App", "components/Corner", "components/Middle", "components/Panel", "components/Figure"].map((name) => readFileSync(new URL(`../src/${name}.svelte`, import.meta.url), "utf8")).join("\n");
  for (const [, name] of src.matchAll(/texts\.(\w+)/g)) assert.ok(texts[name], name);
  for (const name of ["kmh", "mph", "voice_1", "voice_2", "voice_3", "flat_1", "flat_2", "flat_3", "flat_4", "flat_front", "flat_rear", "flat_many"]) assert.ok(texts[name], name);
});
