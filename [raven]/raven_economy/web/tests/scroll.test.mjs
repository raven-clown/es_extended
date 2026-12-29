import { test } from "node:test";
import assert from "node:assert/strict";
import { sideways } from "../src/lib/scroll.js";

function row({ wide = 700, room = 590, tab } = {}) {
  const on = {};
  globalThis.matchMedia = () => ({ matches: false });
  const node = {
    scrollWidth: wide, clientWidth: room, scrollLeft: 0, moved: 0,
    addEventListener: (name, run) => (on[name] = run),
    removeEventListener: (name) => delete on[name],
    getBoundingClientRect: () => ({ left: 0, right: room }),
    scrollBy: ({ left }) => (node.moved = left),
  };
  const action = sideways(node);
  const click = () => on.click({ target: { closest: () => tab && { getBoundingClientRect: () => tab } } });
  return { node, on, action, click };
}

test("the wheel moves a row of tabs that is too long", () => {
  const { node, on } = row();
  let kept = false;
  on.wheel({ deltaX: 0, deltaY: 40, preventDefault: () => (kept = true) });
  assert.equal(node.scrollLeft, 40);
  assert.equal(kept, true);
});

test("a row that fits leaves the wheel alone", () => {
  const { node, on } = row({ wide: 500 });
  on.wheel({ deltaX: 0, deltaY: 40, preventDefault: () => assert.fail() });
  assert.equal(node.scrollLeft, 0);
});

test("a tab that is cut off comes in whole when it is chosen", () => {
  const right = row({ tab: { left: 540, right: 640 } });
  right.click();
  assert.equal(right.node.moved, 62);
  const left = row({ tab: { left: -30, right: 60 } });
  left.click();
  assert.equal(left.node.moved, -42);
  const whole = row({ tab: { left: 100, right: 200 } });
  whole.click();
  assert.equal(whole.node.moved, 0);
});

test("nothing listens after the row is gone", () => {
  const { on, action } = row();
  action.destroy();
  assert.deepEqual(Object.keys(on), []);
});
