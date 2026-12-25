// Which names on the map can be read. All sizes are pixels of the design

// A long name is its first word where there is little room
export function short(name, most = 20) {
  const text = String(name ?? "");
  if ([...text].length <= most) return text;
  const first = text.split(" ")[0];
  return [...first].length <= most ? first : `${[...first].slice(0, most - 1).join("")}…`;
}

const meets = (a, b) => a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom;

// Signs that stand on another one, as in Thai, take no room
const wide = (text, size) => [...String(text)].filter((sign) => !/\p{M}/u.test(sign)).length * size * 0.56 + 6;

const dot = (at, r) => ({ left: at.x - r, right: at.x + r, top: at.y - r, bottom: at.y + r, at });

export function above(at, text) {
  const half = wide(text, 14) / 2;
  return { left: at.x - half, right: at.x + half, top: at.y - 33, bottom: at.y - 15 };
}

export function beside(at, text) {
  return { left: at.x + 12, right: at.x + 14 + wide(text, 13.5), top: at.y - 8, bottom: at.y + 9 };
}

function under(at, lines) {
  const half = Math.max(wide(lines[0], 16), wide(lines[1], 13.5)) / 2;
  return { left: at.x - half, right: at.x + half, top: at.y - 20, bottom: at.y + 22 };
}

// pins = { key, at, r }, names = { key, at, box, always }, the important ones first, zones = { key, spots = at[], lines }
export function readable(pins, names, zones) {
  const shown = new Set();
  const spots = new Map();
  const taken = pins.map((pin) => dot(pin.at, pin.r));
  for (const name of names) {
    if (!name.always && taken.some((box) => box.at !== name.at && meets(box, name.box))) continue;
    taken.push(name.box);
    shown.add(name.key);
  }
  for (const zone of zones) {
    const found = zone.spots.findIndex((at) => !taken.some((box) => meets(box, under(at, zone.lines))));
    if (found < 0) continue;
    taken.push(under(zone.spots[found], zone.lines));
    spots.set(zone.key, found);
  }
  return { shown, spots };
}
