import { reduced, smooth } from "./motion.js";

export const GLIDE = "cubic-bezier(0.22, 1, 0.36, 1)";
export const SPIN = "cubic-bezier(0.12, 0.6, 0.14, 1)";
export const SWAY = "cubic-bezier(0.45, 0, 0.55, 1)";

export function director(speed = 1) {
  const live = new Set();
  const timers = new Set();
  const holds = new Set();
  const tweens = new Set();
  let fast = reduced();
  const rate = Math.max(0.1, Number(speed) || 1);

  function move(node, frames, { duration = 250, easing = GLIDE, delay = 0, onframe } = {}) {
    if (!node) return Promise.resolve();
    const run = node.animate(frames, { duration: fast ? 0 : duration / rate, delay: fast ? 0 : delay / rate, easing, fill: "both" });
    live.add(run);
    let frame = 0;
    const look = () => {
      onframe(node);
      frame = requestAnimationFrame(look);
    };
    if (onframe && !fast) frame = requestAnimationFrame(look);
    return run.finished
      .catch(() => {})
      .then(() => {
        cancelAnimationFrame(frame);
        live.delete(run);
        if (!node.isConnected) return;
        run.commitStyles();
        run.cancel();
      });
  }

  function tween(step, { duration = 600, ease = smooth, delay = 0 } = {}) {
    if (fast) return Promise.resolve(step(1));
    return new Promise((resolve) => {
      const start = performance.now() + delay / rate;
      const entry = {
        finish() {
          cancelAnimationFrame(entry.frame);
          tweens.delete(entry);
          step(1);
          resolve();
        },
      };
      const go = (now) => {
        const at = (now - start) / (duration / rate);
        if (at >= 1) return entry.finish();
        if (at >= 0) step(ease(at));
        entry.frame = requestAnimationFrame(go);
      };
      entry.frame = requestAnimationFrame(go);
      tweens.add(entry);
    });
  }

  function wait(ms) {
    if (fast) return Promise.resolve();
    return new Promise((resolve) => {
      const entry = { resolve };
      entry.id = setTimeout(() => {
        timers.delete(entry);
        resolve();
      }, ms / rate);
      timers.add(entry);
    });
  }

  function hold() {
    if (fast) return Promise.resolve();
    return new Promise((resolve) => holds.add(resolve));
  }

  function release() {
    for (const resolve of holds) resolve();
    holds.clear();
  }

  function skip() {
    fast = true;
    for (const run of live) run.finish();
    for (const entry of [...tweens]) entry.finish();
    for (const entry of timers) {
      clearTimeout(entry.id);
      entry.resolve();
    }
    timers.clear();
    release();
  }

  return { move, tween, wait, hold, release, skip };
}

export function ticker(sound, gap = 70) {
  let last = null;
  let at = 0;
  return (place) => {
    if (place === last) return;
    const first = last === null;
    last = place;
    const now = performance.now();
    if (first || now - at < gap) return;
    at = now;
    sound("tick");
  };
}

export function placeOf(node) {
  return new DOMMatrix(getComputedStyle(node).transform);
}
