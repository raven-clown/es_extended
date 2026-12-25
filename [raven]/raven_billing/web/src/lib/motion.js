export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;

const level = (t) => t;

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

export function dissolve(node, { duration = 180, delay = 0 } = {}) {
  return { duration: reduced() ? 0 : duration, delay: reduced() ? 0 : delay, easing: level, css: (t) => `opacity:${t}` };
}

export const glideTo = { duration: () => (reduced() ? 0 : 250), easing: glideOut };

const places = (list) => new Map([...list.children].map((node) => [node, node.getBoundingClientRect().top]));

// Rows that get a new place glide there. Rows on their way out stay in the flow, so nothing lies on top of each other
export function glide(list, before) {
  const running = [...list.children].flatMap((node) => node.getAnimations().filter((animation) => animation.id === "glide"));
  running.forEach((animation) => animation.cancel());
  if (reduced()) return;
  for (const [node, top] of places(list)) {
    const from = before.get(node);
    if (from === undefined || Math.abs(from - top) < 1) continue;
    node.animate([{ transform: `translateY(${from - top}px)` }, { transform: "none" }], { duration: 250, easing: "cubic-bezier(0.22, 1, 0.36, 1)", id: "glide" });
  }
}

glide.places = places;

export function fold(node) {
  const height = node.offsetHeight;
  return { duration: reduced() ? 0 : 250, easing: (t) => 1 - glideOut(1 - t), css: (t) => `height:${t * height}px;overflow:hidden;opacity:${t}` };
}

export const unfold = (node) => ({ ...fold(node), easing: glideOut });

export function tearOff(sheet) {
  if (!sheet || reduced()) return;
  const ghost = sheet.cloneNode(true);
  const fields = ghost.querySelectorAll("input");
  sheet.querySelectorAll("input").forEach((input, i) => (fields[i].value = input.value));
  const lists = ghost.querySelectorAll("[data-more]");
  Object.assign(ghost.style, { position: "absolute", inset: "0", zIndex: "3", pointerEvents: "none", transformOrigin: "0% 0%" });
  ghost.setAttribute("aria-hidden", "true");
  ghost.dataset.torn = "";
  ghost.inert = true;
  sheet.parentNode.appendChild(ghost);
  sheet.querySelectorAll("[data-more]").forEach((list, i) => (lists[i].scrollTop = list.scrollTop));
  const flight = ghost.animate(
    [
      { transform: "translateY(0) rotate(0deg)" },
      { transform: "translateY(104%) rotate(2deg)" },
    ],
    { duration: 480,easing: "cubic-bezier(0.22, 1, 0.36, 1)", fill: "forwards" },
  );
  flight.finished.catch(() => {}).then(() => ghost.remove());
}
