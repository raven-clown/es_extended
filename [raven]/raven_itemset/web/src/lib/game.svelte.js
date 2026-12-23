import { chances, passed, t, toneOf, ui } from "./state.svelte.js";
import { amountOf, bestOf, guaranteeOf, limitsOf, list, mostOf, pairs, rarityOf, statusOf, summaryOf, weightOf } from "./rules.js";
import { fill, num, percent, short, span } from "./format.js";

export const game = $state({ count: 1 });

export const act = { buy() {}, skip() {}, release() {}, done() {}, take() {}, lock() {}, tab() {}, close() {} };

export const busy = () => ui.phase === "asking" || ui.phase === "playing";
export const won = () => ui.phase === "won";
export const most = () => mostOf(ui.set, ui.state, ui.held, passed());
export const secret = () => ui.set.hidePrizes === true;
export const rows = () => (won() ? summaryOf(ui.results) : []);
export const several = () => won() && ui.results.length > 1;
export const paidFor = () => ui.options.showOnly === true;

const dollars = (thing, n) => `${thing.kind === "account" ? "$" : ""}${n}`;

export function goods() {
  const { set } = ui;
  const can = chances();
  const left = pairs(ui.state.left);
  const owned = new Set(list(ui.state.owned));
  const targets = new Set(set.guarantee?.choose ? list(set.guarantee.targets) : []);
  const drawn = [...set.prizes].sort((a, b) => weightOf({ prize: b }) - weightOf({ prize: a }));
  const read = (prize) => {
    const gone = left.get(prize.id) === 0;
    let note = rarityOf(ui.rarities, prize.rarity).label;
    if (prize.kind === "nothing") note = "";
    else if (gone) note = t("gone");
    else if (prize.stock === 1) note = t("only_one");
    else if (owned.has(prize.id)) note = t("owned");
    else if (prize.stock && !set.pool) note = fill(t("left"), left.get(prize.id) ?? prize.stock);
    const chance = can.get(prize.id);
    const shown = !set.hideChances && chance !== undefined && !(set.kind === "all" && chance === 100) && set.kind !== "pick";
    return {
      id: prize.id, prize, gone, note, tone: toneOf(prize), amount: amountOf(prize, prize.count, prize.most), chance: shown ? percent(chance) : "",
      left: left.get(prize.id), stock: prize.stock, target: targets.has(prize.id), locked: ui.state.lock === prize.id, owned: owned.has(prize.id),
    };
  };
  const extra = (prize, note, kind) => ({ ...read(prize), id: `${kind}:${prize.id}`, note, chance: "", target: false, kind });
  return [...drawn.map(read), ...list(set.always).map((p) => extra(p, t("always"), "always")), ...(set.last ? [extra(set.last, t("last_prize"), "last")] : [])];
}

export function costs() {
  if (ui.state.free != null || paidFor()) return [];
  return list(ui.set.cost).map((thing) => {
    const held = ui.held[thing.id] ?? 0;
    const need = thing.count * game.count;
    return { id: thing.id, thing, label: thing.kind === "account" ? "" : thing.label, amount: thing.kind === "account" ? `$${short(need)}` : need > 1 ? `x${short(need)}` : "", held: dollars(thing, num(held)), lacking: held < need };
  });
}

export function status() {
  return statusOf(ui.set, ui.state, ui.held, ui.picks, passed());
}

export function reason() {
  const { set } = ui;
  const now = status();
  if (now.kind === "missing") {
    const thing = list(set.cost).find((c) => (ui.held[c.id] ?? 0) < c.count);
    return thing ? fill(t("missing"), dollars(thing, short(thing.count - (ui.held[thing.id] ?? 0)))) : "";
  }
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
  const go = { key: "go", label: why ?? (won() ? t("again") : (ui.locale.go?.[set.style] ?? set.label)), times: !why && game.count > 1 ? game.count : 0, main: true, off: status().kind !== "ready", run: () => act.buy() };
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
