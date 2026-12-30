import assert from "node:assert/strict";
import { test } from "node:test";
import { rgb, variables } from "../src/lib/look.js";
import { keys, next, state, time } from "../src/lib/plate.js";

const texts = {
  under: "Under a minute", minutes: "%s min", hours: "%s h %s min", grown: "Ready", stands: "Waits", do_stop: "Stop", do_water: "Water", do_feed: "Feed", can_empty: "Empty",
};
const setup = { texts, keys: { use: "E", feed: "G", stop: "X" } };

test("the time reads like a time", () => {
  assert.deepEqual([0, 1, 59, 60, 135].map((minutes) => time(minutes, texts)), ["Under a minute", "1 min", "59 min", "1 h 0 min", "2 h 15 min"]);
});

test("ready comes before dry, dry before the time", () => {
  assert.equal(state({ ready: true, dry: true, left: 0 }, texts).kind, "good");
  assert.equal(state({ dry: true, left: -1 }, texts).kind, "bad");
  assert.deepEqual(state({ left: 5 }, texts), { text: "5 min", kind: "time" });
});

test("a key is only there when it does something", () => {
  assert.deepEqual(keys({ use: true, text: "do_water", feed: true }, setup), [{ key: "E", text: "Water" }, { key: "G", text: "Feed" }]);
  assert.deepEqual(keys({ use: false, text: "can_empty" }, setup), [{ key: null, text: "Empty" }]);
  assert.deepEqual(keys({}, setup), []);
  assert.deepEqual(keys({ work: "Watering", use: true, text: "do_water" }, setup), [{ key: "X", text: "Stop" }]);
});

test("another plant is another plate, the same one stays", () => {
  const plate = (id, more) => ({ action: "plate", plate: { id, ...more }, x: 0.5, y: 0.5 });
  let items = next([], plate(1));
  items = next(items, plate(1, { percent: 3 }));
  assert.deepEqual(items, [{ key: 1, plate: { id: 1, percent: 3 }, x: 0.5, y: 0.5, leaving: false, swap: false }]);
  items = next(items, { ...plate(2), x: 0.7 });
  assert.deepEqual(items.map((item) => [item.key, item.x, item.leaving]), [[1, 0.5, true], [2, 0.7, false]]);
  items = next(items, { action: "at", x: 0.1, y: 0.2 });
  assert.deepEqual(items.map((item) => item.x), [0.5, 0.1], "the one that leaves stays where it was");
  items = next(items, plate(1));
  assert.deepEqual(items.map((item) => item.key), [1, 2, 3], "back again before it was gone");
  items = next(items, { action: "plate" });
  assert.ok(items.every((item) => item.leaving));
  assert.equal(next([], { action: "plate" }).length, 0);
});

test("a plant in another state fades over the old one in the same place", () => {
  let items = next([], { action: "plate", plate: { id: 1, food: 0 }, x: 0.5, y: 0.5 });
  items = next(items, { action: "plate", plate: { id: 1, food: 0, dry: true }, x: 0.5, y: 0.5 });
  assert.deepEqual(items.map((item) => [item.swap, item.leaving]), [[true, true], [true, false]]);
  items = next(items, { action: "at", x: 0.6, y: 0.5 });
  assert.deepEqual(items.map((item) => item.x), [0.6, 0.6], "both move with the camera");
  items = next(items, { action: "plate", plate: { id: 1, food: 0, work: "Watering" }, x: 0.6, y: 0.5 });
  assert.equal(items.filter((item) => !item.leaving).length, 1);
});

test("the look of the config", () => {
  assert.equal(rgb("#0aaffb"), "10, 175, 251");
  assert.equal(rgb("red"), null);
  assert.deepEqual(variables({ scale: 9, colors: { value: "#0AAFFB", danger: "#010203" } }), { "--scale": 1.6, "--red-rgb": "1, 2, 3" });
  assert.deepEqual(variables({}), { "--scale": 1 });
});
