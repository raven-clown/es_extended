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

// Comes up a little while it appears
export function rise(node, { duration = 250, delay = 0, far = 12 } = {}) {
  return { duration: reduced() ? 0 : duration, delay: reduced() ? 0 : delay, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateY(calc(${u * far} * var(--u)))` };
}

// A row that gets another place. Many rows, or a place far away, do not move
export function glide(node, { from, to }, { on = true } = {}) {
  const y = from.top - to.top;
  const near = Math.abs(y) < 1200;
  return { duration: reduced() || !on || !near ? 0 : 250, easing: glideOut, css: (t, u) => `transform:translateY(${(y * u).toFixed(2)}px)` };
}

// Runs `then` when what is new on the page was painted, which is once frames come quickly again. Returns what stops it
export function painted(then) {
  let count = 0;
  let before = 0;
  let frame = requestAnimationFrame(function look(now) {
    count += 1;
    if ((count > 3 && now - before < 34) || count > 12) then();
    else {
      before = now;
      frame = requestAnimationFrame(look);
    }
  });
  return () => cancelAnimationFrame(frame);
}
