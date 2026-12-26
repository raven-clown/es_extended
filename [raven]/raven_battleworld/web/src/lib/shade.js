// Colours of the two sides. A gang picks any colour, on the screen it still has to be seen and to differ from the other one

export function rgb(text) {
  const found = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(String(text ?? "").trim());
  return found ? found.slice(1).map((part) => parseInt(part, 16)) : null;
}

const hex = (c) => `#${c.map((v) => Math.round(Math.max(0, Math.min(255, v))).toString(16).padStart(2, "0")).join("")}`;

export const mix = (a, b, part) => a.map((v, i) => v + (b[i] - v) * part);

export const light = (c) => (0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]) / 255;

const far = (a, b) => Math.hypot(...a.map((v, i) => v - b[i]));

const WHITE = [255, 255, 255];
const NIGHT = [8, 12, 22];
const LEAST = 0.34;
const APART = 90;

function seen(c) {
  let part = 0;
  while (light(mix(c, WHITE, part)) < LEAST && part < 1) part += 0.05;
  // Almost white says nothing next to white text
  return light(c) > 0.86 ? mix(c, NIGHT, 0.22) : mix(c, WHITE, part);
}

const usualOf = (list) => [rgb(list?.[0]) ?? [10, 175, 251], rgb(list?.[1]) ?? [240, 146, 74]];

function shades(c) {
  return { main: hex(c), high: hex(mix(c, WHITE, 0.5)), low: hex(mix(c, NIGHT, 0.6)), deep: hex(mix(c, NIGHT, 0.8)), text: hex(mix(c, WHITE, 0.45)), raw: c.map((v) => Math.round(v)) };
}

// The first one keeps its colour, the second one moves away when both look alike
export function pair(a, b, usual) {
  const spare = usualOf(usual);
  const first = seen(rgb(a) ?? spare[0]);
  let second = seen(rgb(b) ?? spare[1]);
  if (far(first, second) < APART) second = far(first, spare[1]) >= APART ? spare[1] : spare[0];
  return [shades(first), shades(second)];
}
