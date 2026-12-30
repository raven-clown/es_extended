export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

export const glide = () => (reduced() ? "auto" : "smooth");

const level = (t) => t;

export function dissolve(node, { duration = 180, delay = 0 } = {}) {
  return { duration: reduced() ? 0 : duration, delay: reduced() ? 0 : delay, easing: level, css: (t) => `opacity:${t}` };
}
