import { flip } from "svelte/animate";
import { msOf } from "./format.js";

export const EASE = "cubic-bezier(0.22, 1, 0.36, 1)";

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
  if (typeof document === "undefined") return fallback;
  const v = msOf(getComputedStyle(document.documentElement).getPropertyValue(name));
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

const PIN = { position: "", left: "", top: "", width: "", height: "", transform: "", pointerEvents: "" };
const spots = new WeakMap();

export function remember(container) {
  if (!container) return;
  for (const el of container.children) {
    if (el.style.position === "absolute") continue;
    spots.set(el, { left: el.offsetLeft, top: el.offsetTop, width: el.offsetWidth, height: el.offsetHeight });
  }
}

function pin(node) {
  const s = spots.get(node) || { left: node.offsetLeft, top: node.offsetTop, width: node.offsetWidth, height: node.offsetHeight };
  Object.assign(node.style, {
    position: "absolute",
    left: `${s.left}px`,
    top: `${s.top}px`,
    width: `${s.width}px`,
    height: `${s.height}px`,
    transform: "",
    pointerEvents: "none",
  });
}

export function tileOut(node) {
  pin(node);
  const pinned = true;
  let left = false;
  const base = "";
  return {
    duration: reduced() ? 0 : 150,
    easing: smooth,
    tick: (t) => {
      if (t < 1) left = true;
      else if (left && pinned) Object.assign(node.style, PIN);
    },
    css: (t, u) => `opacity:${t};transform:${base}scale(${1 - 0.04 * u});filter:blur(${2 * u}px)`,
  };
}

export function pageIn(node, { from = 1 } = {}) {
  const dist = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--page-slide-distance")) || 8;
  const blur = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--page-blur")) || 3;
  return {
    duration: reduced() ? 0 : cssMs("--page-slide-dur", 250),
    easing: smooth,
    css: (t, u) => `opacity:${t};transform:translateX(${from * dist * u}px);filter:blur(${blur * u}px)`,
  };
}

export function sideways(node) {
  const onwheel = (e) => {
    if (node.scrollWidth <= node.clientWidth) return;
    e.preventDefault();
    node.scrollLeft += e.deltaY || e.deltaX;
  };
  node.addEventListener("wheel", onwheel, { passive: false });
  return { destroy: () => node.removeEventListener("wheel", onwheel) };
}

export function tearOff() {
  return {
    duration: reduced() ? 0 : 400,
    css: (t) => `opacity:${1 - t * t};transform:translateX(${smooth(t) * 34}px) rotate(${smooth(t) * 4}deg)`,
  };
}

export function fadeBlur() {
  return {
    duration: reduced() ? 0 : 150,
    easing: smooth,
    css: (t, u) => `opacity:${t};filter:blur(${2 * u}px)`,
  };
}
