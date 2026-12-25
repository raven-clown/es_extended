import { tick } from "svelte";
import { drag } from "./drag.js";
import { moves } from "./motion.js";

// Brings the chosen one of a row to the middle, so it is never cut off at the edge. The value only says when to look again
export function centred(node) {
  async function look() {
    await tick();
    const one = node.querySelector(":scope > .on");
    if (one) node.scrollTo({ left: one.offsetLeft - (node.clientWidth - one.offsetWidth) / 2, behavior: moves() ? "smooth" : "auto" });
  }
  look();
  return { update: look };
}

// A row that goes sideways follows the wheel and the pointer
export function sideways(node) {
  let from = 0;
  const wheel = (e) => {
    if (node.scrollWidth <= node.clientWidth || Math.abs(e.deltaX) > Math.abs(e.deltaY)) return;
    e.preventDefault();
    node.scrollLeft += e.deltaY;
  };
  node.addEventListener("wheel", wheel, { passive: false });
  const pull = drag(node, { start: () => ((from = node.scrollLeft), true), move: (by) => (node.scrollLeft = from - by.x) });
  return {
    destroy() {
      node.removeEventListener("wheel", wheel);
      pull.destroy();
    },
  };
}
