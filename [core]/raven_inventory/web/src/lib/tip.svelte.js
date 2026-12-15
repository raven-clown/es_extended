import { ui } from "./state.svelte.js";

export const tip = $state({ open: false, title: "", lines: [], x: 0, top: 0, bottom: 0 });

const DELAY = 420;
let timer = null;
let owner = null;

function hide() {
  clearTimeout(timer);
  timer = null;
  owner = null;
  tip.open = false;
}

export function tooltip(node, value) {
  let current = value;

  const show = () => {
    clearTimeout(timer);
    timer = setTimeout(() => {
      if (!current?.title || ui.drag || ui.menu || ui.dialog) return;
      const r = node.getBoundingClientRect();
      owner = node;
      tip.title = current.title;
      tip.lines = current.lines || [];
      tip.x = r.left + r.width / 2;
      tip.top = r.top;
      tip.bottom = r.bottom;
      tip.open = true;
    }, DELAY);
  };
  const leave = () => {
    if (owner === node || timer) hide();
  };

  node.addEventListener("pointerenter", show);
  node.addEventListener("pointerleave", leave);
  node.addEventListener("pointerdown", hide);
  node.addEventListener("contextmenu", hide);
  node.addEventListener("wheel", hide, { passive: true });

  return {
    update(next) {
      current = next;
      if (owner === node) {
        if (!next?.title) hide();
        else {
          tip.title = next.title;
          tip.lines = next.lines || [];
        }
      }
    },
    destroy() {
      if (owner === node) hide();
      node.removeEventListener("pointerenter", show);
      node.removeEventListener("pointerleave", leave);
      node.removeEventListener("pointerdown", hide);
      node.removeEventListener("contextmenu", hide);
      node.removeEventListener("wheel", hide);
    },
  };
}
