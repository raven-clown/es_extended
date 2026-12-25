const SVG = "http://www.w3.org/2000/svg";
const ARROWS = { UP: 0, RIGHT: 90, DOWN: 180, LEFT: -90 };
const NAMES = { RETURN: "Enter", NUMPADENTER: "Enter", BACK: "Back", BACKSPACE: "Back", ESCAPE: "Esc", SPACE: "Space", TAB: "Tab" };

export function el(tag, name, parent, text) {
  const node = document.createElement(tag);
  if (tag === "button") node.type = "button";
  if (name) node.className = name;
  if (text !== undefined) node.textContent = text;
  if (parent) parent.append(node);
  return node;
}

export function chevron(name, parent) {
  const svg = document.createElementNS(SVG, "svg");
  svg.setAttribute("viewBox", "0 0 7 12");
  svg.setAttribute("class", name);
  const path = document.createElementNS(SVG, "path");
  path.setAttribute("d", name === "l" ? "M6 1L1 6l5 5" : "M1 1l5 5-5 5");
  svg.append(path);
  parent.append(svg);
  return svg;
}

export function cap(key, parent) {
  const node = el("kbd", "", parent);
  if (key in ARROWS) {
    const svg = document.createElementNS(SVG, "svg");
    svg.setAttribute("viewBox", "0 0 10 10");
    svg.setAttribute("aria-label", key);
    svg.style.transform = `rotate(${ARROWS[key]}deg)`;
    const path = document.createElementNS(SVG, "path");
    path.setAttribute("d", "M5 2.500 8.500 7.500h-7z");
    svg.append(path);
    node.append(svg);
  } else {
    node.textContent = NAMES[key] ?? key;
  }
  return node;
}

export function hint(keys, text, parent) {
  const known = keys.filter(Boolean);
  if (!known.length) return;
  const node = el("span", "", parent);
  for (const key of known) cap(key, node);
  node.append(text);
}

export const fill = (text, ...values) => values.reduce((out, value) => out.replace(/%[sd]/, () => String(value)), String(text ?? ""));

export const units = (value) => `calc(${value} * var(--u))`;

// The same in pixels of this screen
export const pixels = (value) => (value * window.innerHeight * (Number(document.documentElement.style.getPropertyValue("--scale")) || 1)) / 1080;

export const reduced = () => typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches;
