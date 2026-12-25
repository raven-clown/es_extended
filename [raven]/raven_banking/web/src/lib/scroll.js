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
  node.addEventListener("transitionend", look);
  watch();
  return {
    destroy() {
      sizes.disconnect();
      children.disconnect();
      node.removeEventListener("scroll", look);
      node.removeEventListener("transitionend", look);
    },
  };
}

export function glide(node) {
  let first = true;
  const inner = node.firstElementChild;
  const fit = () => {
    const pad = parseFloat(getComputedStyle(node).paddingTop) * 2 || 0;
    if (first) node.style.transition = "none";
    node.style.height = `${inner.offsetHeight + pad}px`;
    if (!first) return;
    void node.offsetHeight;
    node.style.transition = "";
    first = false;
  };
  const sizes = new ResizeObserver(fit);
  sizes.observe(inner);
  fit();
  return { destroy: () => sizes.disconnect() };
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
