import assert from "node:assert/strict";
import { test } from "node:test";
import { more } from "../src/lib/scroll.js";

class Watcher {
  observe() {}
  disconnect() {}
}

test("the faded edge goes once the cards stopped moving", () => {
  globalThis.ResizeObserver = Watcher;
  globalThis.MutationObserver = Watcher;
  const node = Object.assign(new EventTarget(), { dataset: {}, children: [], scrollHeight: 360, clientHeight: 309, scrollTop: 44 });
  const { destroy } = more(node);
  assert.equal(node.dataset.more, "true");
  node.scrollHeight = 353;
  node.dispatchEvent(new Event("transitionend"));
  assert.equal(node.dataset.more, "false");
  destroy();
  node.scrollHeight = 500;
  node.dispatchEvent(new Event("transitionend"));
  assert.equal(node.dataset.more, "false");
});
