// Follows the pointer in the pixels of the phone, however large it is on the screen. start may answer false to leave it alone
export function drag(node, handlers) {
  let from = null;
  const spot = (e) => ({ x: (e.clientX - from.x) / from.k, y: (e.clientY - from.y) / from.k });
  const down = (e) => {
    if (e.button !== 0 || handlers.start?.(e) === false) return;
    from = { x: e.clientX, y: e.clientY, k: node.getBoundingClientRect().width / node.offsetWidth || 1, at: e.timeStamp, moved: false };
    window.addEventListener("pointermove", move);
    window.addEventListener("pointerup", up);
    window.addEventListener("pointercancel", up);
  };
  const move = (e) => {
    const by = spot(e);
    if (!from.moved && Math.hypot(by.x, by.y) < 6) return;
    from.moved = true;
    handlers.move?.(by, e);
  };
  const up = (e) => {
    window.removeEventListener("pointermove", move);
    window.removeEventListener("pointerup", up);
    window.removeEventListener("pointercancel", up);
    const by = spot(e);
    const { moved, at } = from;
    from = null;
    if (moved) {
      // The click that follows a drag is no click
      const stop = (event) => event.stopPropagation();
      window.addEventListener("click", stop, { capture: true, once: true });
      setTimeout(() => window.removeEventListener("click", stop, { capture: true }), 60);
    }
    handlers.end?.(by, { moved, speed: Math.max(1, e.timeStamp - at) });
  };
  node.addEventListener("pointerdown", down);
  return {
    update: (next) => (handlers = next),
    destroy: () => node.removeEventListener("pointerdown", down),
  };
}
