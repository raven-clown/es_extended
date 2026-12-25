export const KINDS = ["sell", "buy", "trade", "mission"];

export function primary(offer) {
  const side = offer.trade === "sell" ? offer.give : offer.get;
  return side.find((e) => e.t === "item") || offer.give.find((e) => e.t === "item") || side[0];
}

export function held(view, e) {
  if (!view) return 0;
  if (e.t === "tickets") return view.gang?.tickets ?? 0;
  return e.t === "item" ? view.have?.[e.name] ?? 0 : view.accounts?.[e.name] ?? 0;
}

export function afford(offer, view) {
  let n = Infinity;
  for (const e of offer.give) n = Math.min(n, Math.floor(held(view, e) / e.count));
  return n === Infinity ? 0 : n;
}

export function maxTimes(offer, view) {
  let n = Math.min(offer.max ?? 1, afford(offer, view));
  if (offer.left != null) n = Math.min(n, offer.left);
  if (offer.stock != null) n = Math.min(n, offer.stock);
  return Math.max(0, n);
}

export function stateOf(offer, view) {
  if (offer.locked) return "locked";
  if (offer.left === 0) return "done";
  if (offer.stock === 0) return "sold_out";
  if (afford(offer, view) < 1) return "missing";
  return "ok";
}

export function entryLabel(e, view, accounts, tickets) {
  if (e.t === "tickets") return tickets ?? e.name;
  if (e.t === "item") return view?.labels?.[e.name] ?? e.name;
  return accounts?.[e.name]?.label ?? e.name;
}

export function rewards(offer) {
  const main = offer.get.find((e) => e.t === "tickets") ?? offer.get[0];
  return { main, more: offer.get.filter((e) => e !== main) };
}

// The small ticket: what goes in and what comes out, or the thing and its price when it is bought
export function faceOf(offer) {
  if (offer.trade === "buy") return { pic: primary(offer), main: offer.give[0], more: offer.give.slice(1) };
  return { pic: offer.give.find((e) => e.t === "item") ?? offer.give[0], ...rewards(offer) };
}

const givesTickets = (offer) => offer.get.some((e) => e.t === "tickets");

export function ticketsFirst(offers) {
  return [...offers.filter(givesTickets), ...offers.filter((o) => !givesTickets(o))];
}

export function opensOn(offers, view, tickets) {
  const own = tickets ? offers.filter(givesTickets) : [];
  const list = own.length ? own : offers;
  return list.find((o) => stateOf(o, view) === "ok") ?? list[0] ?? null;
}

export function accountIcon(name, accounts) {
  return accounts?.[name]?.icon ?? "cash";
}

export function iconOf(e, accounts) {
  if (e.t === "item") return null;
  return e.t === "tickets" ? "ticket" : accountIcon(e.name, accounts);
}

export function toneOf(e) {
  if (e.t === "item") return "item";
  if (e.name === "money") return "ok";
  if (e.name === "black_money") return "warn";
  return "text";
}

export function matches(offer, query, view, tickets) {
  if (!query) return true;
  const q = query.trim().toLowerCase();
  if (!q) return true;
  if (offer.label.toLowerCase().includes(q)) return true;
  return [...offer.give, ...offer.get].some((e) => e.name.toLowerCase().includes(q) || String((e.t === "tickets" ? tickets : view?.labels?.[e.name]) ?? "").toLowerCase().includes(q));
}

export function kindsIn(offers) {
  const set = new Set(offers.map((o) => o.kind));
  return KINDS.filter((k) => set.has(k));
}
