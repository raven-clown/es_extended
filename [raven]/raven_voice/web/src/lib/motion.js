const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

const easeOut = (t) => 1 - (1 - t) ** 4;

// Comes up a little while it appears, and leaves quicker than it came
export function rise(node, { duration = 250 } = {}) {
  return { duration: reduced() ? 0 : duration, easing: easeOut, css: (t, u) => `opacity:${t};transform:translateY(calc(${u * 8} * var(--u)))` };
}
