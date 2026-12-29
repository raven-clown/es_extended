export function sideways(node) {
  const calm = matchMedia("(prefers-reduced-motion: reduce)");
  const roll = (e) => {
    if (node.scrollWidth <= node.clientWidth || e.deltaX !== 0) return;
    e.preventDefault();
    node.scrollLeft += e.deltaY;
  };
  // A tab that is cut off comes in whole when it is chosen
  const chosen = (e) => {
    const tab = e.target.closest(".t-tab");
    if (!tab || node.scrollWidth <= node.clientWidth) return;
    const room = node.getBoundingClientRect();
    const at = tab.getBoundingClientRect();
    const by = at.left < room.left + 12 ? at.left - room.left - 12 : Math.max(0, at.right - room.right + 12);
    if (by) node.scrollBy({ left: by, behavior: calm.matches ? "auto" : "smooth" });
  };
  node.addEventListener("wheel", roll, { passive: false });
  node.addEventListener("click", chosen);
  return {
    destroy() {
      node.removeEventListener("wheel", roll);
      node.removeEventListener("click", chosen);
    },
  };
}
