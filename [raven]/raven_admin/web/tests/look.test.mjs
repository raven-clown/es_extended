import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { applyLook, litOf } from "../src/lib/look.js";

function page() {
  const set = {};
  const known = { "#ffb340": "rgb(255, 179, 64)", "#ff4040": "rgb(255, 64, 64)" };
  globalThis.document = {
    documentElement: { style: { setProperty: (name, value) => (set[name] = value) } },
    createElement: () => ({ style: {}, remove() {} }),
    body: { appendChild() {} },
  };
  globalThis.getComputedStyle = (node) => ({ color: known[node.style.color] });
  globalThis.CSS = { supports: (_, value) => value in known };
  return set;
}

test("the accent of the config reaches the tinted parts and the lit letters", () => {
  const set = page();
  applyLook({ colors: { accent: "#ffb340" } });
  assert.deepEqual(set, { "--accent": "#ffb340", "--accent-rgb": "255, 179, 64", "--lit": litOf("255, 179, 64") });
  assert.equal(set["--lit"], "rgb(255, 222, 171)");
});

test("another color leaves the lit letters, and what is no color is left out", () => {
  const set = page();
  applyLook({ colors: { danger: "#ff4040", success: "no color" } });
  assert.deepEqual(set, { "--dead": "#ff4040", "--dead-rgb": "255, 64, 64" });
});

test("a focus ring is an outline, and inside a list it stays in the button so the edge does not cut it", () => {
  const css = readFileSync(new URL("../src/styles/admin.css", import.meta.url), "utf8");
  for (const [, rule] of css.matchAll(/:focus-visible[^{]*\{([^}]*)\}/g)) assert.doesNotMatch(rule, /box-shadow/);
  for (const list of [".scroll", ".skel-area > .t-skel-content", ".give-catalog > .shelves > .t-page"]) {
    const rule = css.split("}").find((one) => one.includes(`${list} button:focus-visible`));
    assert.match(rule || "", /outline-offset: calc\(-2/, list);
  }
});
