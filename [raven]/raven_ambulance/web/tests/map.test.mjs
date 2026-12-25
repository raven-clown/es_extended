import assert from "node:assert/strict";
import { test } from "node:test";
import { above, beside, readable, short } from "../src/lib/labels.js";
import { LAKE, LAND, inside, middles, path, zoneAt } from "../src/lib/land.js";

test("places people know are on the land, the sea and the lake are not", () => {
  const land = [[195, -933], [-1040, -2740], [1850, 3680], [-110, 6460], [-1220, -1490], [1690, 2600], [-2300, 380], [450, 5570], [2680, 1500], [-3170, 1080]];
  for (const [x, y] of land) assert.equal(inside(LAND, x, y), true, `${x} ${y}`);
  for (const [x, y] of [[-3600, 3000], [3500, -3000], [0, -4000], [0, 7600], [4300, 1000]]) assert.equal(inside(LAND, x, y), false, `${x} ${y}`);
  assert.equal(inside(LAKE, 700, 4050), true);
  assert.equal(inside(LAKE, 1850, 3680), false);
});

test("a line goes through its points, north is up", () => {
  const line = path([[0, 10], [100, -20], [200, 30]]);
  assert.match(line, /^M0 -10C.* 100 20C.* 200 -30$/);
  assert.match(path([[0, 0], [9, 0], [9, 9]], true), /Z$/);
});

test("the first zone that fits is the zone, one without areas is everywhere else", () => {
  const zones = [{ areas: [[0, 0, 10, 10], [50, 50, 60, 60]] }, { areas: [[5, 5, 20, 20]] }, {}];
  assert.deepEqual([[7, 7], [55, 60], [15, 15], [99, 0]].map(([x, y]) => zoneAt(zones, x, y)), [0, 0, 1, 2]);
  assert.equal(zoneAt(zones.slice(0, 2), 99, 0), -1);
});

test("the name of a zone stands inside it, one in the sea has none", () => {
  const zones = [{ areas: [[-2300, -3700, 1500, 480]] }, { areas: [[-9000, -9000, -8000, -8000]] }, {}];
  const found = middles(zones);
  assert.ok(found[0].length > 20 && found[2].length > 20);
  assert.equal(found[1].length, 0);
  assert.equal(zoneAt(zones, found[0][0].x, found[0][0].y), 0);
  assert.ok(found[0].every((spot, i) => i === 0 || spot.room <= found[0][i - 1].room));
});

test("a name that would cover another one is left out, the important ones first", () => {
  const a = { x: 100, y: 100 };
  const b = { x: 110, y: 104 };
  const names = (first, second) => [{ key: "a", at: a, box: above(a, "Marisa Quinn"), always: first }, { key: "b", at: b, box: above(b, "Theo Lang"), always: second }];
  const seen = (list) => [...readable([{ at: a, r: 1 }, { at: b, r: 1 }], list, []).shown].join("");
  assert.equal(seen(names()), "a");
  assert.equal(seen(names().reverse()), "b");
  assert.equal(seen(names(false, true)), "ab");
  const far = { x: 400, y: 100 };
  assert.equal([...readable([], [names()[0], { key: "c", at: far, box: beside(far, "You") }], []).shown].join(""), "ac");
});

test("the name of a zone takes the first free place", () => {
  const at = { x: 0, y: 0 };
  const zone = { key: 0, lines: ["In the city", "$1,500"], spots: [{ x: 5, y: 5 }, { x: 300, y: 5 }] };
  assert.equal(readable([], [], [zone]).spots.get(0), 0);
  assert.equal(readable([{ at, r: 11 }], [], [zone]).spots.get(0), 1);
  assert.equal(readable([{ at, r: 11 }, { at: { x: 300, y: 0 }, r: 11 }], [], [zone]).spots.has(0), false);
});

test("a long name is its first word, and cut when that is long too", () => {
  assert.deepEqual([short("Rosa Imani"), short("Maximiliana Featherstonehaugh"), short("A".repeat(30), 10), short(undefined)], ["Rosa Imani", "Maximiliana", `${"A".repeat(9)}…`, ""]);
});
