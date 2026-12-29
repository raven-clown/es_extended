export function more(node) {
  const look = () => {
    node.dataset.more = String(node.scrollHeight - node.clientHeight - node.scrollTop > 4);
  };
  const sizes = new ResizeObserver(look);
  const watch = () => {
    sizes.disconnect();
    sizes.observe(node);
    for (const child of node.children) sizes.observe(child);
    look();
  };
  const children = new MutationObserver(watch);
  children.observe(node, { childList: true });
  node.addEventListener("scroll", look, { passive: true });
  watch();
  return {
    destroy() {
      sizes.disconnect();
      children.disconnect();
      node.removeEventListener("scroll", look);
    },
  };
}

export function sideways(node) {
  const roll = (e) => {
    if (node.scrollWidth <= node.clientWidth || e.deltaX !== 0) return;
    e.preventDefault();
    node.scrollLeft += e.deltaY;
  };
  node.addEventListener("wheel", roll, { passive: false });
  return { destroy: () => node.removeEventListener("wheel", roll) };
}
