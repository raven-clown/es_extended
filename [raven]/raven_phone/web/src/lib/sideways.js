import { drag } from "./drag.js";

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
