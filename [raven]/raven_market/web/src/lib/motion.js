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

const level = (t) => t;

export function dissolve(node, { duration = 180, delay = 0 } = {}) {
  return { duration: reduced() ? 0 : duration, delay: reduced() ? 0 : delay, easing: level, css: (t) => `opacity:${t}` };
}

// From the side it comes from. way is 1 or -1
export function pass(node, { way = 1, duration = 250, far = 5 } = {}) {
  return { duration: reduced() ? 0 : duration, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateX(${u * way * far}%)` };
}

export function fold(node) {
  const height = node.offsetHeight;
  return { duration: reduced() ? 0 : 250, easing: (t) => 1 - glideOut(1 - t), css: (t) => `height:${t * height}px;overflow:hidden;opacity:${t}` };
}
