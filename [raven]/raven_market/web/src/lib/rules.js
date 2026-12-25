// What the server decides anyway, so the page can say it before somebody clicks

// A cart here is a list of { good, times }

export const worth = (cart) => cart.reduce((sum, line) => sum + line.good.price * line.times, 0);

// The same rounding as shared/domain/price.lua, one tax on the whole sum
export function bill(sum, way, tax) {
  const extra = way === "bank" && tax > 0 ? Math.ceil((sum * tax) / 100 - 0.000001) : 0;
  return { sum, tax: extra, total: sum + extra };
}

export const missing = (have, total) => Math.max(0, total - Math.floor(Number(have) || 0));

export const most = (good, amount) => (amount ? Math.max(1, good?.max ?? 1) : 1);

const others = (cart, good) => cart.filter((line) => line.good.n !== good.n);
const heavy = (line) => (line.good.weight ?? 0) * line.good.count * line.times;

// What the bag weighs with the cart in it, added up in the order of the server
export const loaded = (cart, bag) => cart.reduce((sum, line) => sum + heavy(line), bag.weight);

// How often a good can be in the cart next to the rest of it: the amount of the shop, the limit of the item and the weight of the bag
export function room(good, cart, bag, amount) {
  const rest = others(cart, good);
  const same = rest.filter((line) => line.good.kind === good.kind && line.good.name === good.name);
  const have = bag.have.get(good.n) ?? 0;
  if (good.kind === "weapon") return have > 0 || same.length ? 0 : 1;
  let top = most(good, amount);
  if (good.limit != null) {
    const taken = same.reduce((sum, line) => sum + line.good.count * line.times, have);
    top = Math.min(top, Math.floor((good.limit - taken) / good.count));
  }
  const each = (good.weight ?? 0) * good.count;
  if (bag.max != null && each > 0) {
    // The server adds up the same decimals, so the last step is tried and not calculated
    top = Math.min(top, Math.floor((bag.max - loaded(rest, bag)) / each) + 1);
    while (top > 0 && loaded([...rest, { good, times: top }], bag) > bag.max) top -= 1;
  }
  return Math.max(0, top);
}

// The most of a good that can be paid next to the rest of the cart
export function affordable(good, cart, limit, have, way, tax) {
  const sum = worth(others(cart, good));
  let low = 0;
  let high = limit;
  while (low < high) {
    const middle = Math.ceil((low + high) / 2);
    if (bill(sum + good.price * middle, way, tax).total <= Math.floor(Number(have) || 0)) low = middle;
    else high = middle - 1;
  }
  return low;
}

// Whether every line still fits. The bag can fill up while the cart is there
export const fits = (cart, bag, amount) => cart.every((line) => line.times <= room(line.good, cart, bag, amount));

// Holding a button: how long until the next step, and how far it goes
export function pace(steps) {
  return { wait: steps === 0 ? 380 : Math.max(45, Math.round(150 * 0.86 ** (steps - 1))), step: steps < 14 ? 1 : steps < 30 ? 5 : 10 };
}

// One less, or many less while the button is held. Holding stops at one, only a new press takes the last one away
export const fewer = (value, step, held, least) => (value - step >= 1 ? value - step : held || value > 1 ? 1 : least);

export function onShelf(goods, category, query) {
  const words = String(query ?? "").trim().toLowerCase();
  return goods.filter((good) => (!category || good.category === category) && (!words || String(good.label ?? good.name).toLowerCase().includes(words)));
}

// Categories without goods are not worth a click
export const filled = (categories, goods) => categories.filter((category) => goods.some((good) => good.category === category.name));

export function ladder(goods) {
  const levels = new Map();
  for (const good of goods) {
    const level = good.level ?? 0;
    if (!levels.has(level)) levels.set(level, []);
    levels.get(level).push(good);
  }
  return [...levels].sort((a, b) => a[0] - b[0]).map(([level, list]) => ({ level, goods: list }));
}

// How full the line of the welfare is on its way to each level, 0 to 1
export function track(levels, signs) {
  let from = 0;
  return levels.map((level) => {
    const part = level.signs > from ? (signs - from) / (level.signs - from) : 1;
    from = Math.max(from, level.signs);
    return Math.min(1, Math.max(0, part));
  });
}

export function nextLevel(levels, signs) {
  const at = levels.findIndex((level) => !level.open && !level.low);
  return at < 0 ? null : { level: at + 1, more: Math.max(1, levels[at].signs - signs) };
}

export function thingCount(thing, money, num) {
  if (thing.kind === "account") return money(thing.count);
  return thing.count > 1 ? num(thing.count) : "";
}

// "ce702e" as "206, 112, 46". A color too dark to be seen on the dark page is lifted
export function toneOf(hex) {
  const n = parseInt(String(hex || "").replace("#", ""), 16);
  if (!Number.isFinite(n)) return "138, 146, 160";
  const parts = [(n >> 16) & 255, (n >> 8) & 255, n & 255];
  const light = 0.3 * parts[0] + 0.59 * parts[1] + 0.11 * parts[2];
  const lift = light < 78 ? (78 - light) / 255 : 0;
  return parts.map((part) => Math.round(part + (255 - part) * lift)).join(", ");
}

// The pen stroke of a name, always the same one for the same name. In a box of 120 by 34
export function stroke(name) {
  let seed = 11;
  for (const sign of String(name ?? "")) seed = (seed * 131 + sign.codePointAt(0)) % 2147483647;
  const next = (from, to) => {
    seed = (seed * 48271) % 2147483647;
    return Math.round((from + ((seed % 1000) / 1000) * (to - from)) * 10) / 10;
  };
  let x = 4;
  const to = (wide) => (x = Math.round((x + wide) * 10) / 10);
  const kind = (seed >> 9) % 4;
  let path;
  // The first letter: a high loop, a round one, a bar with a hook, or two peaks
  if (kind === 0) path = `M${x} ${next(18, 27)}C${x + 6} -2 ${x + 22} 0 ${to(next(9, 14))} ${next(24, 29)}`;
  else if (kind === 1) path = `M${x + 18} ${next(4, 9)}C${x} ${next(1, 5)} ${x - 6} 30 ${to(next(13, 18))} ${next(24, 28)}S${x + 9} ${next(6, 12)} ${x - 3} ${next(9, 14)}S${x + 2} 25 ${to(next(6, 10))} ${next(20, 24)}`;
  else if (kind === 2) path = `M${x} ${next(6, 10)}L${x + next(20, 28)} ${next(3, 6)}M${x + 13} 5C${x + 11} 16 ${x + 10} 30 ${x + 2} 28S${x + 16} 18 ${to(next(18, 24))} ${next(19, 23)}`;
  else path = `M${x} 28C${x + 4} 14 ${x + 7} 2 ${to(9)} 3S${x + 2} 24 ${x + 4} 24S${x + 8} 3 ${to(12)} 5S${x + 1} 26 ${to(next(6, 9))} 23`;
  const flat = next(0, 1);
  const loops = 2 + Math.round(next(0, 4));
  for (let i = 0; i < loops; i += 1) {
    const wide = next(5, 15);
    const high = next(0, 1) > 0.75 ? next(2, 6) : 11 + flat * 7;
    path += `S${(x + wide * next(0.3, 1.1)).toFixed(1)} ${high} ${to(wide)} ${next(18, 24)}`;
  }
  return `${path}S${(x + 12).toFixed(1)} ${next(6, 26)} ${Math.min(117, x + next(12, 40)).toFixed(1)} ${next(10, 27)}`;
}
