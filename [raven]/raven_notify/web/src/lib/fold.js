// Makes room for a row and takes it away again. The browser of the game can not animate the rows of a grid

const EASE = "cubic-bezier(0.22, 1, 0.36, 1)";
export const OPEN = 250;
export const WAIT = 150;
export const CLOSE = 200;

// side is "height" or "width". from is where it starts, without it the row starts at the size it has now
export function fold(node, open, side = "height", from = null) {
  const size = () => parseFloat(getComputedStyle(node)[side]) || 0;
  const now = from ?? size();
  for (const running of node.getAnimations()) running.cancel();
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const move = node.animate([{ [side]: `${now}px` }, { [side]: `${open ? size() : 0}px` }], {
    duration: calm ? 0 : open ? OPEN : CLOSE,
    delay: calm || open ? 0 : WAIT,
    easing: EASE,
    fill: open ? "backwards" : "both",
  });
  node.classList.add("folding");
  move.onfinish = () => node.classList.toggle("folding", !open);
  return move;
}
