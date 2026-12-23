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

export const EASE = "cubic-bezier(0.22, 1, 0.36, 1)";
export const easing = bezier(0.22, 1, 0.36, 1);
const still = () => matchMedia("(prefers-reduced-motion: reduce)").matches;
const ms = (n) => (still() ? 0 : n);

export const page = () => ({ duration: ms(250), easing, css: (t, u) => `opacity:${Math.min(1, t * 1.6)};transform:translateX(${u * 30}px)` });
export const sheet = () => ({ duration: ms(250), easing, css: (t, u) => `transform:translateY(${u * 104}%)` });
export const fade = (_, { time = 200 } = {}) => ({ duration: ms(time), easing, css: (t) => `opacity:${t}` });
export const pop = () => ({ duration: ms(250), easing, css: (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u})` });
export const drop = () => ({ duration: ms(250), easing, css: (t, u) => `opacity:${Math.min(1, t * 1.5)};transform:translateY(${u * -28}px) scale(${1 - 0.03 * u})` });
export const fold = (node) => {
  const height = node.offsetHeight;
  return { duration: ms(250), easing, css: (t) => `opacity:${t};height:${height * t}px;overflow:hidden` };
};
export const lift = () => ({ duration: ms(260), easing, css: (t, u) => `transform:translateY(${u * -100}%)` });
