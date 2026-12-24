// The right button, or the left one held for a moment
export function hold(node, run) {
  let timer = null;
  let from = null;
  const stop = () => {
    clearTimeout(timer);
    from = null;
  };
  const down = (e) => {
    if (e.button !== 0) return;
    from = { x: e.clientX, y: e.clientY };
    clearTimeout(timer);
    timer = setTimeout(() => {
      from = null;
      const quiet = (event) => {
        event.stopPropagation();
        event.preventDefault();
      };
      window.addEventListener("click", quiet, { capture: true, once: true });
      window.addEventListener("pointerup", () => setTimeout(() => window.removeEventListener("click", quiet, { capture: true }), 60), { once: true });
      run();
    }, 460);
  };
  const move = (e) => from && Math.hypot(e.clientX - from.x, e.clientY - from.y) > 8 && stop();
  const menu = (e) => {
    e.preventDefault();
    stop();
    run();
  };
  const on = { pointerdown: down, pointermove: move, pointerup: stop, pointerleave: stop, contextmenu: menu };
  for (const [name, fn] of Object.entries(on)) node.addEventListener(name, fn);
  return {
    update: (next) => (run = next),
    destroy() {
      stop();
      for (const [name, fn] of Object.entries(on)) node.removeEventListener(name, fn);
    },
  };
}
