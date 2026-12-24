import { flip } from "svelte/animate";

// cubic-bezier(0.22, 1, 0.36, 1), the one curve of the window
function bezier(x1, y1, x2, y2) {
  const at = (t, p1, p2) => ((1 - 3 * p2 + 3 * p1) * t + (3 * p2 - 6 * p1)) * t * t + 3 * p1 * t;
  const slope = (t, p1, p2) => 3 * (1 - 3 * p2 + 3 * p1) * t * t + 2 * (3 * p2 - 6 * p1) * t + 3 * p1;
  return (x) => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 8; i++) {
      const err = at(t, x1, x2) - x;
      const d = slope(t, x1, x2);
      if (Math.abs(err) < 1e-5 || Math.abs(d) < 1e-6) break;
      t -= err / d;
    }
    return at(Math.min(1, Math.max(0, t)), y1, y2);
  };
}

export const smooth = bezier(0.22, 1, 0.36, 1);

export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

export const shuffle = (node, rects) => flip(node, rects, { duration: reduced() ? 0 : 250, easing: smooth });

// A page, a tab or a dialog comes up a little and settles
export const rise = (node, { y = 6, duration = 250 } = {}) => ({
  duration: reduced() ? 0 : duration,
  easing: smooth,
  css: (t, u) => `opacity:${t};transform:translateY(${y * u}px)`,
});

export const pop = (node, { duration = 250 } = {}) => ({
  duration: reduced() ? 0 : duration,
  easing: smooth,
  css: (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u})`,
});

export const fade = (node, { duration = 150 } = {}) => ({
  duration: reduced() ? 0 : duration,
  easing: smooth,
  css: (t) => `opacity:${t}`,
});
