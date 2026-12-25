function bezier(x1, y1, x2, y2) {
  const at = (t, a, b) => ((1 - 3 * b + 3 * a) * t + (3 * b - 6 * a)) * t * t + 3 * a * t;
  const slope = (t, a, b) => 3 * (1 - 3 * b + 3 * a) * t * t + 2 * (3 * b - 6 * a) * t + 3 * a;
  return (x) => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 8; i++) {
      const d = slope(t, x1, x2);
      if (Math.abs(d) < 1e-6) break;
      t -= (at(t, x1, x2) - x) / d;
    }
    return at(Math.min(1, Math.max(0, t)), y1, y2);
  };
}

// config.motion.lua fills these before anything is drawn
export let EASE = "cubic-bezier(0.22, 1, 0.36, 1)";
let ease = bezier(0.22, 1, 0.36, 1);
let times = {};
let share = 1;
let still = false;

export const ms = (name) => (still || matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : Math.round((times[name] ?? 250) * share));
export const moves = () => ms("normal") > 0;

export function setMotion(cfg, off) {
  times = cfg.times;
  share = cfg.length / 100;
  still = off || !cfg.enable;
  EASE = `cubic-bezier(${cfg.curve.join(", ")})`;
  ease = bezier(...cfg.curve);
  const root = document.documentElement;
  root.classList.toggle("still", still);
  root.style.setProperty("--ease", EASE);
  for (const name of Object.keys(times)) root.style.setProperty(`--d-${name}`, `${Math.round(times[name] * share)}ms`);
}

export const eased = (x) => ease(x);
const move = (name, css) => ({ duration: ms(name), easing: ease, css });

export const page = () => move("page", (t, u) => `opacity:${Math.min(1, t * 1.6)};transform:translateX(${u * 30}px)`);
export const sheet = () => move("sheet", (t, u) => `transform:translateY(${u * 104}%)`);
export const fade = () => move("fade", (t) => `opacity:${t}`);
export const pop = () => move("normal", (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u})`);
export const drop = () => move("banner", (t, u) => `opacity:${Math.min(1, t * 1.5)};transform:translateY(${u * -28}px) scale(${1 - 0.03 * u})`);
export const rise = () => move("banner", (t, u) => `opacity:${Math.min(1, t * 1.5)};transform:translateY(${u * 24}px)`);
export const fold = (node) => {
  const height = node.offsetHeight;
  return move("normal", (t) => `opacity:${t};height:${height * t}px;overflow:hidden`);
};
// Leaves without holding its place, what comes instead is already there
export const leave = (node) => {
  const width = node.offsetWidth;
  return move("fade", (t) => `position:absolute;width:${width}px;margin-bottom:0;pointer-events:none;opacity:${t}`);
};
export const print = () => move("open", (t, u) => `clip-path:inset(0 0 ${u * 100}% 0);transform:translateY(${u * -26}px)`);
export const stamp = () => move("normal", (t, u) => `opacity:${t * 0.86};transform:rotate(-9deg) scale(${1 + 0.3 * u})`);
export const lift = () => move("lock", (t, u) => `transform:translateY(${u * -100}%)`);
