// Geometry of everything round. Angles are in degrees, 0 is to the right and they grow clockwise

export function at(center, radius, degrees) {
  const angle = (degrees * Math.PI) / 180;
  return [center + radius * Math.cos(angle), center + radius * Math.sin(angle)];
}

const short = (value) => Math.round(value * 100) / 100;

export function arc(center, radius, from, sweep) {
  const [x, y] = at(center, radius, from);
  // A whole circle ends where it begins and would not be drawn
  const [X, Y] = at(center, radius, from + Math.sign(sweep) * Math.min(Math.abs(sweep), 359.9));
  return `M${short(x)} ${short(y)}A${radius} ${radius} 0 ${Math.abs(sweep) > 180 ? 1 : 0} ${sweep > 0 ? 1 : 0} ${short(X)} ${short(Y)}`;
}

// How far apart the numbers of a speed dial are, so that they never touch
export function stepOf(top) {
  if (top < 120) return 20;
  if (top <= 440) return 40;
  if (top <= 880) return 80;
  return 200;
}

export function part(value, top) {
  if (!(top > 0) || !(value > 0)) return 0;
  return Math.min(value, top) / top;
}

// The lines around a dial and the numbers next to them
export function ticks({ center, radius, from, sweep, top, step, small, inset = 22, skip = [] }) {
  const list = [];
  for (let i = 0; i * small <= top + 1e-9; i += 1) {
    const value = i * small;
    const large = Math.abs(value / step - Math.round(value / step)) < 1e-9;
    const angle = from + (sweep * value) / top;
    const [x, y] = at(center, radius, angle);
    const [X, Y] = at(center, radius - (large ? 6 : 4), angle);
    const tick = { value, large, line: `M${short(x)} ${short(y)}L${short(X)} ${short(Y)}` };
    if (large && !skip.includes(value)) [tick.x, tick.y] = at(center, radius - inset, angle).map(short);
    list.push(tick);
  }
  return list;
}

// Where the light of a sweep begins and ends, so that it is always brightest at the needle
export function light(center, radius, from, sweep) {
  const points = [];
  for (let i = 0; i <= 12; i += 1) points.push(at(center, radius, from + (sweep * i) / 12));
  const xs = points.map(([x]) => x);
  const ys = points.map(([, y]) => y);
  const left = Math.min(...xs);
  return { x1: short(left), y1: short(Math.max(...ys)), x2: short(left + (Math.max(...xs) - left) * 0.7), y2: short(Math.min(...ys)) };
}

// Turning on over north, and never the long way round
export function nearest(before, heading) {
  return before + ((((heading - before) % 360) + 540) % 360) - 180;
}
