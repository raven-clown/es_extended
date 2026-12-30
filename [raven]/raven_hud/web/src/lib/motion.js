export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

function bezier(x1, y1, x2, y2) {
  const at = (a, b, t) => 3 * a * t * (1 - t) ** 2 + 3 * b * t * t * (1 - t) + t ** 3;
  return (x) => {
    let from = 0;
    let to = 1;
    for (let i = 0; i < 18; i += 1) {
      const middle = (from + to) / 2;
      if (at(x1, x2, middle) < x) from = middle;
      else to = middle;
    }
    return at(y1, y2, (from + to) / 2);
  };
}

export const glideOut = bezier(0.22, 1, 0.36, 1);

export function dissolve(node, { duration = 180 } = {}) {
  return { duration: reduced() ? 0 : duration, easing: (t) => t, css: (t) => `opacity:${t}` };
}

// Comes up a little while it appears
export function rise(node, { duration = 250, far = 12 } = {}) {
  return { duration: reduced() ? 0 : duration, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateY(calc(${u * far} * var(--u)))` };
}

export function grow(node, { duration = 250 } = {}) {
  return { duration: reduced() ? 0 : duration, easing: glideOut, css: (t, u) => `opacity:${t};transform:scale(${1 - 0.04 * u})` };
}
