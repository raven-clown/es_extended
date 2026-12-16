import { flip } from "svelte/animate";

function bezier(x1, y1, x2, y2) {
  const a = (p1, p2) => 1 - 3 * p2 + 3 * p1;
  const b = (p1, p2) => 3 * p2 - 6 * p1;
  const c = (p1) => 3 * p1;
  const at = (t, p1, p2) => ((a(p1, p2) * t + b(p1, p2)) * t + c(p1)) * t;
  const slope = (t, p1, p2) => 3 * a(p1, p2) * t * t + 2 * b(p1, p2) * t + c(p1);
  return (x) => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 8; i++) {
      const err = at(t, x1, x2) - x;
      if (Math.abs(err) < 1e-5) break;
      const d = slope(t, x1, x2);
      if (Math.abs(d) < 1e-6) break;
      t -= err / d;
    }
    t = Math.min(1, Math.max(0, t));
    return at(t, y1, y2);
  };
}

export const smooth = bezier(0.22, 1, 0.36, 1);

export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

export function cssMs(name, fallback) {
  const v = parseFloat(getComputedStyle(document.documentElement).getPropertyValue(name));
  return Number.isFinite(v) ? v : fallback;
}

export function shuffle(node, rects) {
  return flip(node, rects, { duration: reduced() ? 0 : 250, easing: smooth });
}

export function tileIn() {
  return {
    duration: reduced() ? 0 : 250,
    easing: smooth,
    css: (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u});filter:blur(${2 * u}px)`,
  };
}

export function tileOut() {
  return {
    duration: reduced() ? 0 : 150,
    easing: smooth,
    css: (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u});filter:blur(${2 * u}px)`,
  };
}

export function fade(node, { duration = 150, delay = 0 } = {}) {
  return {
    delay: reduced() ? 0 : delay,
    duration: reduced() ? 0 : duration,
    easing: smooth,
    css: (t) => `opacity:${t}`,
  };
}
