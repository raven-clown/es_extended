import { test } from "node:test";
import assert from "node:assert/strict";
import { applyLook } from "../src/lib/look.js";

function page() {
  const set = {};
  const known = { "#ffb340": "rgb(255, 179, 64)", "#3ecf8e": "rgb(62, 207, 142)" };
  globalThis.document = {
    documentElement: { style: { setProperty: (name, value) => (set[name] = value) } },
    createElement: () => ({ style: {}, remove() {} }),
    body: { appendChild() {} },
  };
  globalThis.getComputedStyle = (node) => ({ color: known[node.style.color] });
  globalThis.CSS = { supports: (_, value) => value in known };
  return set;
}

test("a color of the config reaches the glow of the card", () => {
  const set = page();
  applyLook({ colors: { accent: "#ffb340", success: "#3ecf8e", danger: "no color" } });
  assert.equal(set["--accent"], "#ffb340");
  assert.equal(set["--accent-rgb"], "255, 179, 64");
  assert.equal(set["--ok-rgb"], "62, 207, 142");
  assert.equal("--red" in set, false);
});

test("a panel color of the config stays the ground of the card", () => {
  const set = page();
  applyLook({ colors: { panel: "#3ecf8e" } });
  assert.deepEqual(set, { "--panel": "#3ecf8e" });
});
