import { call } from "./ui.svelte.js";

// Dragging anywhere next to the panel turns the character, the wheel comes closer. One message for a frame at most
export function turning(node, options) {
  let given = options;
  let at = null;
  let turned = 0;
  let zoomed = 0;
  let frame = 0;

  function post() {
    frame = 0;
    if (turned) call("turn", { by: turned });
    if (zoomed) call("zoom", { by: zoomed });
    turned = 0;
    zoomed = 0;
  }
  const soon = () => (frame ||= requestAnimationFrame(post));

  function down(e) {
    if (e.button > 2 || !given.turn) return;
    at = e.clientX;
    node.setPointerCapture(e.pointerId);
    node.dataset.held = "true";
  }
  function move(e) {
    if (at === null) return;
    turned += (e.clientX - at) / Math.max(1, window.innerWidth);
    at = e.clientX;
    given.used?.();
    soon();
  }
  function up() {
    at = null;
    delete node.dataset.held;
  }
  function wheel(e) {
    if (!given.zoom || !e.deltaY) return;
    zoomed += e.deltaY < 0 ? 1 : -1;
    given.used?.();
    soon();
  }

  node.addEventListener("pointerdown", down);
  node.addEventListener("pointermove", move);
  node.addEventListener("pointerup", up);
  node.addEventListener("pointercancel", up);
  node.addEventListener("wheel", wheel, { passive: true });
  return {
    update: (next) => (given = next),
    destroy() {
      cancelAnimationFrame(frame);
    },
  };
}
