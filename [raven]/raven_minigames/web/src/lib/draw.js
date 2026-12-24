// Paths for the scenes. Degrees go clockwise and 0 is at the top

const n = (value) => Number(value.toFixed(2));

export function polar(cx, cy, r, degrees) {
  const a = ((degrees - 90) * Math.PI) / 180;
  return [n(cx + r * Math.cos(a)), n(cy + r * Math.sin(a))];
}

export function arc(cx, cy, r, from, to) {
  const end = Math.min(to, from + 359.9);
  return `M${polar(cx, cy, r, from).join(" ")}A${r} ${r} 0 ${end - from > 180 ? 1 : 0} 1 ${polar(cx, cy, r, end).join(" ")}`;
}

export const ray = (cx, cy, from, to, degrees) => `M${polar(cx, cy, from, degrees).join(" ")}L${polar(cx, cy, to, degrees).join(" ")}`;

export function box(x, y, w, h, r = 0) {
  const c = Math.max(0, Math.min(r, w / 2, h / 2));
  return `M${n(x + c)} ${n(y)}h${n(w - 2 * c)}q${c} 0 ${c} ${c}v${n(h - 2 * c)}q0 ${c} ${-c} ${c}h${n(2 * c - w)}q${-c} 0 ${-c} ${-c}v${n(2 * c - h)}q0 ${-c} ${c} ${-c}z`;
}

export const hexagon = (x, y, r) => `M${[30, 90, 150, 210, 270, 330].map((a) => polar(x, y, r, a).join(" ")).join("L")}Z`;

// A line through points of [x, y]
export const through = (points) => `M${points.map(([x, y]) => `${n(x)} ${n(y)}`).join("L")}`;

export const times = (count) => Array.from({ length: Math.max(0, Math.floor(count)) }, (_, i) => i);
