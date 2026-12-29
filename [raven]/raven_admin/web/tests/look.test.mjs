import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { applyLook, litOf, onAccent } from "../src/lib/look.js";

function page() {
  const set = {};
  const known = { "#1d4ed8": "rgb(29, 78, 216)", "rgba(40, 10, 10, 0.8)": "rgba(40, 10, 10, 0.8)", "#ffb340": "rgb(255, 179, 64)", "#ff4040": "rgb(255, 64, 64)" };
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
  assert.deepEqual(set, { "--accent": "#ffb340", "--accent-rgb": "255, 179, 64", "--lit": litOf("255, 179, 64"), "--on-accent": "#04121d" });
  assert.equal(set["--lit"], "rgb(255, 222, 171)");
});

test("another color leaves the lit letters, and what is no color is left out", () => {
  const set = page();
  applyLook({ colors: { danger: "#ff4040", success: "no color" } });
  assert.deepEqual(set, { "--dead": "#ff4040", "--dead-rgb": "255, 64, 64" });
});

test("signs on the accent stay readable on a dark one", () => {
  const set = page();
  applyLook({ colors: { accent: "#1d4ed8" } });
  assert.equal(set["--on-accent"], "#ffffff");
  assert.equal(onAccent("10, 175, 251"), "#04121d");
});

test("the color of the window also reaches what stands on the game", () => {
  const set = page();
  applyLook({ colors: { window: "rgba(40, 10, 10, 0.8)" } });
  assert.deepEqual(set, { "--frame": "rgba(40, 10, 10, 0.8)", "--on-game": "rgba(40, 10, 10, 0.8)" });
  const css = readFileSync(new URL("../src/styles/admin.css", import.meta.url), "utf8");
  for (const name of [".hud > .hpill", ".notice"]) {
    const at = css.indexOf(`\n${name} {`);
    assert.match(css.slice(at, css.indexOf("}", at)), /background: .*var\(--on-game\);/, name);
  }
});

test("a chosen item keeps its ring under the pointer", () => {
  const css = readFileSync(new URL("../src/styles/admin.css", import.meta.url), "utf8");
  for (const name of [".qa", ".item", ".tile.pickable", ".tool", ".wx", ".chip"]) {
    assert.ok(css.includes(`\n${name}.on {`), name);
    assert.ok(!css.includes(`\n${name}:not(:disabled):hover {`), name);
  }
});

test("a focus ring is an outline, and inside a list it stays in the button so the edge does not cut it", () => {
  const css = readFileSync(new URL("../src/styles/admin.css", import.meta.url), "utf8");
  for (const [, rule] of css.matchAll(/:focus-visible[^{]*\{([^}]*)\}/g)) assert.doesNotMatch(rule, /box-shadow/);
  for (const list of [".scroll", ".skel-area > .t-skel-content", ".give-catalog > .shelves > .t-page"]) {
    const rule = css.split("}").find((one) => one.includes(`${list} button:focus-visible`));
    assert.match(rule || "", /outline-offset: calc\(-2/, list);
  }
});
