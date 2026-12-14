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
      const err = sx(t) - x;
      const d = dx(t);
      if (Math.abs(err) < 1e-5 || Math.abs(d) < 1e-6) break;
      t -= err / d;
    }
    return sy(Math.min(1, Math.max(0, t)));
  };
}

export const ease = bezier(0.22, 1, 0.36, 1);

const query = typeof window !== "undefined" && window.matchMedia ? window.matchMedia("(prefers-reduced-motion: reduce)") : null;

export function ms(n) {
  return query && query.matches ? 0 : n;
}

export const DUR = { press: 150, fast: 180, base: 250, slow: 400 };

export function rise(node, { y = 6, blur = 3, scale = 1, duration = DUR.base, delay = 0 } = {}) {
  return {
    duration: ms(duration),
    delay: ms(delay),
    easing: ease,
    css: (t, u) => `opacity:${t};transform:translateY(${u * y}px) scale(${scale + (1 - scale) * t});filter:blur(${u * blur}px)`,
  };
}

export function fade(node, { duration = DUR.fast } = {}) {
  return { duration: ms(duration), easing: ease, css: (t) => `opacity:${t}` };
}

export function pop(node, { duration = DUR.base } = {}) {
  return {
    duration: ms(duration),
    easing: ease,
    css: (t, u) => `opacity:${t};transform:scale(${0.96 + 0.04 * t})`,
  };
}
