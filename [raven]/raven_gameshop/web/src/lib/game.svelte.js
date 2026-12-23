import { chances, passed, t, toneOf, ui } from "./state.svelte.js";
import { affordOf, amountOf, bestOf, billOf, guaranteeOf, limitsOf, list, mostOf, offOf, pairs, rarityOf, statusOf, summaryOf, wayOf, waysOf, weightOf } from "./rules.js";
import { fill, num, percent, short, span } from "./format.js";

export const game = $state({ count: 1, way: 0, own: false });

export const act = { buy() {}, skip() {}, release() {}, done() {}, take() {}, lock() {}, tab() {}, close() {} };

export const busy = () => ui.phase === "asking" || ui.phase === "playing";
export const won = () => ui.phase === "won";
const off = () => pairs(ui.state.off);
export const way = () => wayOf(ui.set, ui.held, ui.picks, off(), game.way);
export function fixWay() {
  if (ui.set.kind === "pick" && ui.picks.length === 0) return;
  const now = wayOf(ui.set, ui.held, ui.picks, off(), game.own ? game.way : 0);
  if (now !== game.way) game.own = false;
  game.way = now;
}
export const bill = () => billOf(ui.set, ui.picks, way(), off()) ?? [];
export const most = () => mostOf(ui.set, ui.state, ui.held, passed(), bill(), ui.picks);
export const secret = () => ui.set.hidePrizes === true;
export const rows = () => (won() ? summaryOf(ui.results) : []);
export const several = () => won() && ui.results.length > 1;
export const paidFor = () => ui.options.showOnly === true;

const dollars = (thing, n) => `${thing.kind === "account" ? "$" : ""}${n}`;
export const amountText = (thing, count) => (thing.kind === "account" ? `$${short(count)}` : thing.kind === "custom" ? `${short(count)} ${thing.label}` : `${thing.label}${count > 1 ? ` x${short(count)}` : ""}`);
const costOf = (thing, less = 0) => ({ id: thing.id, thing, count: offOf(thing.count, less), was: less > 0 ? thing.count : 0 });

export function goods() {
  const { set } = ui;
  const can = chances();
  const left = pairs(ui.state.left);
  const owned = new Set(list(ui.state.owned));
  const closed = new Set(list(ui.state.closed));
  const again = new Map(list(ui.state.again).map(([id, count, label]) => [id, { count, label }]));
  const uses = pairs(ui.state.uses);
  const ends = pairs(ui.state.ends);
  const less = off();
  const targets = new Set(set.guarantee?.choose ? list(set.guarantee.targets) : []);
  const places = new Map(set.prizes.map((p, i) => [p.id, i + 1]));
  const drawn = set.prizes.filter((p) => !closed.has(p.id)).sort((a, b) => weightOf({ prize: b }) - weightOf({ prize: a }));
  const read = (prize) => {
    const had = owned.has(prize.id);
    const more = uses.get(prize.id);
    const bought = set.kind === "pick" && (had || more === 0);
    const gone = left.get(prize.id) === 0;
    let note = rarityOf(ui.rarities, prize.rarity).label;
    if (prize.kind === "nothing") note = "";
    else if (gone) note = t("gone");
    else if (prize.stock === 1) note = t("only_one");
    else if (bought) note = t(had ? "owned" : "bought");
    else if (again.has(prize.id)) note = fill(t("again_worth"), again.get(prize.id).count, again.get(prize.id).label);
    else if (had) note = t("owned");
    else if (more != null) note = fill(t("buys"), more);
    else if (prize.stock && !set.pool) note = fill(t("left"), left.get(prize.id) ?? prize.stock);
    const chance = can.get(prize.id);
    const shown = !set.hideChances && chance !== undefined && !(set.kind === "all" && chance === 100) && set.kind !== "pick";
    return {
      id: prize.id, prize, gone, note, tone: toneOf(prize), amount: amountOf(prize, prize.count, prize.most), chance: shown ? percent(chance) : "",
      left: left.get(prize.id), stock: prize.stock, target: targets.has(prize.id), locked: ui.state.lock === prize.id, owned: had, bought, place: places.get(prize.id), can: can.has(prize.id),
      off: less.get(prize.id) ?? 0, ends: ends.has(prize.id) ? Math.max(0, ends.get(prize.id) - passed()) : null,
      prices: list(prize.ways).map((cost) => cost.map((thing) => costOf(thing, less.get(prize.id)))),
    };
  };
  const extra = (prize, note, kind) => ({ ...read(prize), id: `${kind}:${prize.id}`, note, chance: "", target: false, kind });
  return [...drawn.map(read), ...list(set.always).map((p) => extra(p, t("always"), "always")), ...(set.last ? [extra(set.last, t("last_prize"), "last")] : [])];
}

const pricesOf = (cost) =>
  cost.map((thing) => {
    const held = ui.held[thing.id] ?? 0;
    const need = thing.count * game.count;
    return { id: thing.id, thing, text: amountText(thing, need), held: dollars(thing, num(held)), lacking: held < need };
  });

export function costs() {
  if (ui.state.free != null || paidFor()) return [];
  return pricesOf(bill());
}

export function ways() {
  if (ui.state.free != null || paidFor()) return [];
  const now = way();
  return Array.from({ length: waysOf(ui.set, ui.picks) }, (_, i) => i + 1)
    .map((id) => ({ id, bill: billOf(ui.set, ui.picks, id, off()) }))
    .filter((one) => one.bill)
    .map((one) => ({ id: one.id, on: one.id === now, prices: pricesOf(one.bill), lacking: affordOf(one.bill, ui.held) < game.count }));
}

export function status() {
  return statusOf(ui.set, ui.state, ui.held, ui.picks, passed(), bill());
}

export const purse = () => list(ui.set.purse).map((thing) => ({ ...thing, held: num(ui.held[thing.id] ?? 0) }));

export const renews = () => (ui.state.over > 0 ? Math.max(0, ui.state.over - passed()) : null);

export function runsOut() {
  const times = [ui.state.over, ...list(ui.state.ends).map(([, seconds]) => seconds)].filter((n) => n > 0);
  return times.length > 0 && Math.min(...times) + 1 < passed();
}

export function kindText() {
  const { set } = ui;
  const words = t("kinds");
  if (set.kind === "pick") return fill(words.pick, set.pick);
  if (set.kind === "random" && set.rolls > 1) return fill(words.randoms, set.rolls);
  return words[set.kind] ?? "";
}

export function pick(place) {
  if (busy()) return;
  if (won()) ui.phase = "rest";
  game.count = 1;
  if (ui.picks.includes(place)) ui.picks = ui.picks.filter((p) => p !== place);
  else if (ui.set.pick === 1) ui.picks = [place];
  else if (ui.picks.length < ui.set.pick) ui.picks = [...ui.picks, place];
}

export function reason() {
  const { set } = ui;
  const now = status();
  if (now.kind === "missing") {
    const thing = bill().find((c) => (ui.held[c.id] ?? 0) < c.count);
    return thing ? fill(t("missing"), amountText(thing, thing.count - (ui.held[thing.id] ?? 0))) : "";
  }
  if (now.kind === "gone") return goods().find((g) => g.place === now.place)?.note ?? t("gone");
  if (now.kind === "limit_again") return fill(t("limit_again"), span(now.wait, ui.locale));
  if (now.kind === "pick") return set.pick > 1 ? fill(t("chosen"), ui.picks.length, set.pick) : fill(t("choose"), set.pick);
  if (now.kind === "limit_over" || now.kind === "sold_out") return t(now.kind);
  return null;
}

export function moves() {
  const { set } = ui;
  const done = { key: "done", label: t("done"), run: () => act.done() };
  if (busy()) {
    if (ui.holding && set.style === "cards") return [{ key: "release", label: t("flip_rest"), run: () => act.release() }];
    return [{ key: "skip", label: t("skip"), off: !set.skip || ui.phase === "asking", run: () => act.skip() }];
  }
  if (ui.state.waiting > 0) return [...(won() ? [done] : []), { key: "take", label: t("take_waiting"), main: true, run: () => act.take() }];
  if (paidFor()) return [{ ...done, main: true, off: !won() }];
  const why = reason();
  const go = { key: "go", label: why ?? (won() ? t("again") : (ui.locale.go?.[set.style === "panel" && set.kind === "pick" ? "choose" : set.style] ?? set.label)), times: !why && game.count > 1 ? game.count : 0, main: true, off: status().kind !== "ready", run: () => act.buy() };
  return won() ? [done, go] : [go];
}

export function press() {
  const main = moves().find((m) => m.main);
  if (main && !main.off) main.run();
}

export function note() {
  if (ui.message) return ui.message;
  if (ui.state.waiting > 0 && !busy()) return { text: `${fill(t("waiting"), ui.state.waiting)}. ${t("waiting_hint")}`, kind: "warning" };
  const limit = ui.state.free != null ? null : limitsOf(ui.set, ui.state, passed())[0];
  if (ui.state.free > 0) return { text: fill(t("left"), ui.state.free), kind: "info" };
  return { text: limit && !busy() && !reason() ? fill(t("limit_left"), limit.left, limit.count) : "", kind: "info" };
}

export function got(row) {
  const { prize } = row;
  const blank = prize.kind === "nothing";
  if (row.points) return { blank, title: prize.label, amount: `+${short(row.count)} ${row.points}`, rank: t("again_got"), tone: toneOf(prize), points: true };
  return {
    blank,
    title: blank ? t("nothing_title") : prize.label,
    amount: blank ? (prize.label === t("nothing_title") ? "" : prize.label) : row.times > 1 ? `x${row.times}` : amountOf(prize, row.count) || (prize.ammo ? fill(t("rounds"), prize.ammo) : ""),
    rank: blank ? "" : row.last ? t("last") : row.guaranteed ? t("guaranteed") : rarityOf(ui.rarities, prize.rarity).label,
    tone: toneOf(prize),
  };
}

export const best = () => (won() ? bestOf(ui.results) : null);

export function pledge() {
  const at = guaranteeOf(ui.set, ui.state);
  if (!at) return null;
  return { ...at, text: at.next ? t("guarantee_next") : fill(t("guarantee"), at.left), of: fill(t("guarantee_of"), at.points, at.after), ask: at.choose && !ui.state.lock ? t("lock_pick") : "" };
}

export function dots(at, limit) {
  const total = Math.min(at.after, limit);
  const full = at.after <= limit ? at.points : Math.floor((at.points / Math.max(1, at.after - 1)) * (total - 1));
  return Array.from({ length: total }, (_, i) => (i === total - 1 ? "goal" : i < full ? "full" : ""));
}
