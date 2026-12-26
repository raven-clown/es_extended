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

export const beside = (at, text) => ({ left: at.x + 12, right: at.x + 14 + wide(text, 13.5), top: at.y - 8, bottom: at.y + 9 });

// pins = { at, r } what must not be covered, names = { key, at, box } the important ones first
export function readable(pins, names) {
  const shown = new Set();
  const taken = pins.map(({ at, r }) => ({ left: at.x - r, right: at.x + r, top: at.y - r, bottom: at.y + r, at }));
  for (const name of names) {
    if (taken.some((box) => box.at !== name.at && meets(box, name.box))) continue;
    taken.push(name.box);
    shown.add(name.key);
  }
  return shown;
}

// The piece of the map with all the places in it. room is what can be seen in pixels
export function around(places, room, { least, most, start }) {
  if (!places.length) return start;
  const xs = places.map((place) => place.x);
  const ys = places.map((place) => place.y);
  const [west, east, south, north] = [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
  const z = Math.min(room.wide / Math.max(1, east - west), room.high / Math.max(1, north - south));
  return { x: (west + east) / 2, y: (south + north) / 2, z: Math.max(least, Math.min(most, z)) };
}
