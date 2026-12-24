export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

const level = (t) => t;

export const glideTo = { duration: () => (reduced() ? 0 : 250), easing: (t) => 1 - (1 - t) ** 4 };

export function dissolve(node, { leaves = false } = {}) {
  if (leaves) Object.assign(node.style, { position: "absolute", left: "0", right: "0", top: "0", height: `${node.offsetHeight}px`, pointerEvents: "none" });
  return { duration: reduced() ? 0 : leaves ? 90 : 180, easing: level, css: (t) => `opacity:${t}` };
}
