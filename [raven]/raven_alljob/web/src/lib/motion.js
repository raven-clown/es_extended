function bezier(x1, y1, x2, y2) {
  const cx = 3 * x1;
  const bx = 3 * (x2 - x1) - cx;
  const ax = 1 - cx - bx;
  const cy = 3 * y1;
  const by = 3 * (y2 - y1) - cy;
  const ay = 1 - cy - by;
  const sx = (t) => ((ax * t + bx) * t + cx) * t;
  const sy = (t) => ((ay * t + by) * t + cy) * t;
  const dx = (t) => (3 * ax * t + 2 * bx) * t + cx;
  return (x) => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    let t = x;
    for (let i = 0; i < 6; i++) {
      const d = dx(t);
      if (Math.abs(d) < 1e-6) break;
      t -= (sx(t) - x) / d;
    }
    return sy(Math.min(1, Math.max(0, t)));
  };
}

export const ease = bezier(0.22, 1, 0.36, 1);
export const reduced = typeof window !== "undefined" && window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
export const flipMotion = { duration: reduced ? 0 : 250, easing: ease };

const time = (ms) => (reduced ? 0 : ms);

export function modal(node, { out = false } = {}) {
  return {
    duration: time(out ? 150 : 250),
    easing: ease,
    css: (t) => `opacity: ${t}; transform: translate(-50%, -50%) scale(${0.96 + 0.04 * t});`,
  };
}

export function rise(node, { y = 8, blur = 3, duration = 250 } = {}) {
  return {
    duration: time(duration),
    easing: ease,
    css: (t) => `opacity: ${t}; transform: translateY(${(1 - t) * y}px); filter: blur(${(1 - t) * blur}px);`,
  };
}

export function fade(node, { duration = 200, blur = 4 } = {}) {
  return {
    duration: time(duration),
    easing: ease,
    css: (t) => `opacity: ${t}; filter: blur(${(1 - t) * blur}px);`,
  };
}

export function page(node, { x = 8, blur = 3, duration = 250 } = {}) {
  return {
    duration: time(duration),
    easing: ease,
    css: (t) => `opacity: ${t}; transform: translateX(${(1 - t) * x}px); filter: blur(${(1 - t) * blur}px);`,
  };
}

export function slide(node, { x = 16, duration = 250 } = {}) {
  return {
    duration: time(duration),
    easing: ease,
    css: (t) => `opacity: ${t}; transform: translateX(${(1 - t) * x}px);`,
  };
}

export function tabsPill(bar, index) {
  let current = index;
  const move = (animate) => {
    const pill = bar.querySelector(":scope > .pill");
    const tab = bar.querySelectorAll(":scope > .tab")[current];
    if (!pill || !tab) return;
    if (!animate) pill.style.transition = "none";
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
    pill.style.width = `${tab.offsetWidth}px`;
    if (!animate) {
      void pill.offsetWidth;
      pill.style.transition = "";
    }
  };
  const ro = new ResizeObserver(() => move(false));
  ro.observe(bar);
  requestAnimationFrame(() => move(false));
  return {
    update(next) {
      current = next;
      move(true);
    },
    destroy() {
      ro.disconnect();
    },
  };
}
