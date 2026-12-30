import { short } from "./format.js";
import { picturesOf as namesOf } from "./uses.js";

export function list(value) {
  return Array.isArray(value) ? value : [];
}

export function picturesOf(prize, images, vehicles, pieces) {
  const base = String((prize.kind === "vehicle" ? vehicles : images) || "").replace(/\/+$/, "");
  const own = prize.image ? [/[/:]/.test(prize.image) ? prize.image : `${base}/${prize.image}`] : [];
  if (prize.kind === "nothing" || prize.kind === "list" || !prize.name) return own;
  const names = prize.kind === "item" ? namesOf(pieces, prize.name) : [prize.name];
  return [...own, ...names.map((name) => `${base}/${name}.png`)];
}

export function glyphOf(prize, icons, customs) {
  if (prize.kind === "account") return icons?.[prize.name] ?? "cash";
  if (prize.kind === "custom") return customs?.[prize.name]?.icon ?? "star";
  if (prize.kind === "vehicle") return "car";
  if (prize.kind === "list") return "gift";
  if (prize.kind === "nothing") return "x";
  return null;
}

export function amountOf(prize, count = prize.count, most = null) {
  if (["nothing", "vehicle", "weapon", "list"].includes(prize.kind)) return "";
  const range = most > count ? `${short(count)}-${short(most)}` : short(count);
  if (prize.kind === "account") return `$${range}`;
  return count > 1 || most > count ? `x${range}` : "";
}

export function pairs(rows) {
  return new Map(list(rows).map(([id, value]) => [id, value]));
}

export function rarityOf(rarities, rank) {
  return list(rarities)[(Number(rank) || 1) - 1] ?? { name: "common", label: "", color: "#8b93a7" };
}

export function rankOf(rarities, name) {
  const at = list(rarities).findIndex((r) => r.name === name);
  return at < 0 ? 1 : at + 1;
}

export function weightOf(row) {
  return (row.prize.kind === "nothing" ? 0 : (row.prize.rarity ?? 1)) + (row.last ? 0.5 : 0);
}

export function bestOf(results) {
  return list(results).reduce((best, row) => (!best || weightOf(row) > weightOf(best) ? row : best), null);
}

export function summaryOf(results) {
  const out = new Map();
  for (const row of list(results)) {
    const { kind, name, label } = row.prize;
    const single = !row.points && (kind === "vehicle" || kind === "weapon" || kind === "nothing");
    const key = `${kind}:${name}:${label}:${row.points ?? ""}`;
    const old = out.get(key);
    if (!old) out.set(key, { ...row, times: 1 });
    else {
      if (single) old.times += 1;
      else old.count += row.count;
      old.guaranteed = old.guaranteed || row.guaranteed;
      old.last = old.last || row.last;
    }
  }
  return [...out.values()].sort((a, b) => weightOf(b) - weightOf(a));
}

export function leftTotal(set, state) {
  if (!set?.pool) return null;
  const left = pairs(state?.left);
  const own = list(set.prizes);
  return { left: own.reduce((sum, p) => sum + (left.get(p.id) ?? 0), 0), of: own.reduce((sum, p) => sum + (p.stock ?? 0), 0) };
}

export function limitsOf(set, state, passed = 0) {
  return list(set?.limits)
    .map((limit, i) => {
      const row = list(state?.limits)[i];
      if (!row) return null;
      const again = row.left > 0 && row.left - passed <= 0;
      const left = Math.max(0, limit.count - (again ? 0 : row.used));
      return { count: limit.count, per: limit.per, left, wait: left === 0 && row.left > 0 ? row.left - passed : 0, over: left === 0 && !(row.left > 0) };
    })
    .filter(Boolean)
    .sort((a, b) => a.left - b.left || b.over - a.over || b.wait - a.wait);
}

export function affordOf(cost, held) {
  return list(cost).reduce((most, thing) => Math.min(most, Math.floor((held?.[thing.id] ?? 0) / thing.count)), Infinity);
}

export const offOf = (count, off = 0) => Math.ceil((count * (100 - off)) / 100);

export function waysOf(set, picks = []) {
  return Math.max(1, list(set?.ways).length, ...picks.map((place) => list(set.prizes[place - 1]?.ways).length));
}

export function billOf(set, picks = [], way = 1, off = new Map()) {
  const out = new Map();
  const add = (ways, less) => {
    const own = list(ways);
    const cost = own.length === 0 ? [] : own[own.length === 1 ? 0 : way - 1];
    if (!cost) return false;
    for (const thing of cost) {
      const count = offOf(thing.count, less);
      const old = out.get(thing.id);
      if (old) old.count += count;
      else out.set(thing.id, { ...thing, count });
    }
    return true;
  };
  if (!add(set?.ways, 0) || way > waysOf(set, picks)) return null;
  for (const place of picks) if (!add(set.prizes[place - 1]?.ways, off.get(set.prizes[place - 1]?.id))) return null;
  return [...out.values()];
}

export function wayOf(set, held, picks, off, wanted) {
  const ways = Array.from({ length: waysOf(set, picks) }, (_, i) => i + 1);
  const there = ways.filter((way) => billOf(set, picks, way, off));
  if (there.includes(wanted)) return wanted;
  return there.find((way) => affordOf(billOf(set, picks, way, off), held) >= 1) ?? there[0] ?? 1;
}

function roomOf(set, state, picks) {
  const uses = pairs(state?.uses);
  const left = pairs(state?.left);
  return Math.min(Infinity, ...picks.map((place) => {
    const prize = set.prizes[place - 1];
    return Math.min(uses.get(prize?.id) ?? Infinity, left.get(prize?.id) ?? Infinity, prize?.once ? 1 : Infinity);
  }));
}

export function mostOf(set, state, held, passed = 0, bill = billOf(set), picks = []) {
  if (!set) return 0;
  if (state?.free != null) return Math.min(set.most, state.free);
  const limit = limitsOf(set, state, passed)[0];
  const pool = leftTotal(set, state);
  return Math.max(0, Math.min(set.most, affordOf(bill, held), roomOf(set, state, picks), limit ? limit.left : Infinity, pool ? pool.left : Infinity));
}

export function statusOf(set, state, held, picks, passed = 0, bill = billOf(set, picks)) {
  if (state?.waiting > 0) return { kind: "waiting" };
  if (list(state?.chances).length === 0) return { kind: "sold_out" };
  const can = pairs(state.chances);
  const gone = set.kind === "pick" ? picks.find((place) => !can.has(set.prizes[place - 1]?.id)) : undefined;
  if (gone) return { kind: "gone", place: gone };
  if (state?.free != null) {
    if (state.free < 1) return { kind: "done" };
  } else {
    const limit = limitsOf(set, state, passed)[0];
    if (limit?.over) return { kind: "limit_over" };
    if (limit?.left === 0) return { kind: "limit_again", wait: limit.wait };
    if (affordOf(bill, held) < 1) return { kind: "missing" };
  }
  if (set.kind === "pick" && picks.length !== set.pick) return { kind: "pick" };
  return { kind: "ready" };
}

export function guaranteeOf(set, state) {
  const guarantee = set?.guarantee;
  if (!guarantee) return null;
  const points = Math.min(guarantee.after - 1, Number(state?.points) || 0);
  return { points, after: guarantee.after, left: guarantee.after - points, next: points >= guarantee.after - 1, choose: guarantee.choose === true };
}

export function drawFrom(prizes, chances, random = Math.random) {
  const own = list(prizes).filter((p) => (chances.get(p.id) ?? 0) > 0);
  const from = own.length > 0 ? own : list(prizes);
  const weights = from.map((p) => Math.max(4, chances.get(p.id) ?? 1));
  let at = random() * weights.reduce((sum, w) => sum + w, 0);
  for (let i = 0; i < from.length; i++) {
    at -= weights[i];
    if (at < 0) return from[i];
  }
  return from[from.length - 1];
}

export function stripOf(prizes, chances, winner, { lead = [], length = 44, tail = 5 } = {}, random = Math.random) {
  const out = [...lead];
  while (out.length < length) out.push(drawFrom(prizes, chances, random));
  out.push(winner);
  for (let i = 0; i < tail; i++) out.push(drawFrom(prizes, chances, random));
  return { strip: out, at: length };
}

export function lineOf(prizes, winner, reels, random = Math.random) {
  if (winner && winner.kind !== "nothing") return Array.from({ length: reels }, () => winner);
  const real = list(prizes).filter((p) => p.kind !== "nothing");
  const blank = list(prizes).find((p) => p.kind === "nothing") ?? winner;
  const from = real.length > 1 ? real : [...real, blank].filter(Boolean);
  if (from.length === 0) return Array.from({ length: reels }, () => winner);
  const out = Array.from({ length: reels }, () => from[Math.min(from.length - 1, Math.floor(random() * from.length))]);
  if (from.length > 1 && out.every((p) => p.id === out[0].id)) out[reels - 1] = from[(from.indexOf(out[0]) + 1) % from.length];
  return out;
}

export function hopsOf(count, goal, most = 48) {
  const least = Math.max(2, Math.ceil(16 / count)) * count + goal;
  if (least <= most) return Array.from({ length: least + 1 }, (_, i) => i % count);
  const hops = Math.min(most, count);
  return Array.from({ length: hops + 1 }, (_, i) => (((goal - hops + i) % count) + count) % count);
}

export function segmentsOf(prizes, least = 8) {
  const own = list(prizes);
  const out = [...own];
  while (own.length > 0 && out.length < least) out.push(...own);
  return out;
}

export function tornOf(total, left, shown, first = []) {
  const cells = Math.min(shown, Math.max(1, total));
  const mix = (i) => ((i * 7919 + 13) % 104729) % 251;
  const order = Array.from({ length: cells }, (_, i) => i).sort((a, b) => mix(a) - mix(b) || a - b);
  const gone = left > 0 ? Math.min(cells - 1, Math.round(((total - left) / total) * cells)) : cells;
  const mine = first.filter((i) => i < cells);
  const torn = new Set([...mine, ...order.filter((i) => !mine.includes(i))].slice(0, gone));
  return Array.from({ length: cells }, (_, i) => torn.has(i));
}
