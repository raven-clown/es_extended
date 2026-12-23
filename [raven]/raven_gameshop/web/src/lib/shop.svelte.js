import { applyLook } from "./look.js";
import { fetchNui, inGame } from "./nui.js";
import { list } from "./rules.js";
import { tick, ui } from "./state.svelte.js";

export const shop = $state({
  shown: false,
  visible: false,
  store: null,
  numbers: {},
  since: 0,
  order: null,
  ordered: 0,
  page: "front",
  pack: null,
  own: "",
  channel: null,
  asking: false,
  paid: null,
  history: { 1: null, 2: null },
  message: null,
});

let messageTimer = 0;
let hideTimer = 0;
let serial = 0;

export const w = (key) => ui.locale.shop?.[key] ?? key;
export const lapsed = () => Math.max(0, ui.clock - shop.since);

export function shopSay(text, kind = "info") {
  clearTimeout(messageTimer);
  shop.message = { text, kind, serial: ++serial };
  messageTimer = setTimeout(() => (shop.message = null), 7000);
}

function triples(flat, width, read) {
  const out = [];
  for (let i = 0; i < list(flat).length; i += width) out.push(read(flat.slice(i, i + width)));
  return out;
}

export function setNumbers(numbers) {
  shop.numbers = {
    bonus: numbers.bonus ?? 0,
    customs: Array.isArray(numbers.customs) ? {} : numbers.customs ?? {},
    promos: new Map(triples(numbers.promos, 2, ([index, seconds]) => [index, seconds])),
    sets: new Map(triples(numbers.sets, 2, ([index, seconds]) => [index, seconds])),
    channels: list(numbers.channels),
    packages: new Map(triples(numbers.packages, 6, ([index, price, points, bonus, left, seconds]) => [index, { price, points, bonus, left, seconds }])),
  };
  tick();
  shop.since = ui.clock;
}

export function setOrder(order) {
  shop.order = order ?? null;
  tick();
  shop.ordered = ui.clock;
}

export function enter(msg) {
  const fresh = !shop.shown;
  clearTimeout(hideTimer);
  for (const key of ["images", "vehicles", "big"]) ui[key] = msg[key];
  ui.icons = msg.icons ?? {};
  ui.customs = msg.customs ?? {};
  ui.rarities = msg.rarities ?? [];
  if (msg.locale) ui.locale = msg.locale;
  if (!ui.shown) applyLook(msg.look);
  shop.look = msg.look;
  shop.held = msg.held ?? {};
  shop.store = msg.store;
  setNumbers(msg.numbers ?? {});
  setOrder(msg.order);
  shop.asking = false;
  if (!fresh) return;
  shop.page = shop.order ? "topup" : "front";
  shop.pack = null;
  shop.channel = null;
  shop.own = "";
  shop.paid = null;
  shop.history = { 1: null, 2: null };
  shop.message = null;
  shop.shown = true;
  requestAnimationFrame(() => requestAnimationFrame(() => (shop.visible = shop.shown)));
}

export function leave(tell = true) {
  if (!shop.shown) return;
  if (tell) fetchNui("leave");
  shop.visible = false;
  hideTimer = setTimeout(() => (shop.shown = false), 160);
}

export function go(page) {
  if (shop.page === page) return;
  shop.page = page;
  shop.paid = null;
  fetchNui("sound", { name: "tick" });
  if (page === "history") shop.history = { 1: null, 2: null };
}

export function ask(kind) {
  fetchNui("history", { kind });
}

export const setOf = (index) => shop.store.sets.find((set) => set.index === index);

export function lead(where) {
  if (!where) return null;
  if (where === "topup") return shop.store.topup ? { run: () => go("topup"), label: w("topup") } : null;
  const section = shop.store.sections.find((one) => one.name === where);
  if (section) return { run: () => go(section.name), label: section.label };
  const set = shop.store.sets.find((one) => one.name === where);
  return set ? { run: () => visit(set), label: w("look"), set } : null;
}

export function visit(set) {
  if (closedOf(set)) return;
  shop.message = null;
  if (inGame) fetchNui("visit", { index: set.index });
  else window.dispatchEvent(new CustomEvent("mock", { detail: set.style }));
}

export function closedOf(set) {
  if (!shop.numbers.sets?.has(set.index)) return null;
  return { seconds: Math.max(0, shop.numbers.sets.get(set.index) - lapsed()) };
}

export const promotions = () =>
  list(shop.store?.promotions)
    .filter((promo) => shop.numbers.promos.has(promo.index) && (promo.go !== "topup" || shop.store.topup))
    .map((promo) => ({ ...promo, seconds: shop.numbers.promos.get(promo.index) ? Math.max(0, shop.numbers.promos.get(promo.index) - lapsed()) : null }));

export const packages = () =>
  list(shop.store?.packages)
    .filter((pack) => shop.numbers.packages.has(pack.index))
    .map((pack) => {
      const now = shop.numbers.packages.get(pack.index);
      const seconds = now.seconds > 0 ? Math.max(0, now.seconds - lapsed()) : null;
      return { ...pack, was: now.price < pack.price ? pack.price : 0, price: now.price, points: now.points, bonus: now.bonus, left: now.left < 0 ? null : now.left, seconds };
    });

export function levels(packs) {
  const order = [...new Set(packs.map((pack) => pack.points))].sort((a, b) => a - b);
  return (pack) => (order.length < 2 ? 3 : 1 + Math.round((order.indexOf(pack.points) * 4) / (order.length - 1)));
}

export const channels = () => list(shop.store?.channels).filter((one) => shop.numbers.channels.includes(one.index));

export function baht(satang) {
  const n = satang / 100;
  const text = n.toLocaleString("en-US", { minimumFractionDigits: satang % 100 ? 2 : 0, maximumFractionDigits: 2 });
  return `${shop.store?.topup?.symbol ?? ""}${text}`;
}

export function ownSatang() {
  const own = shop.store.topup?.own;
  const text = String(shop.own).trim();
  if (!own || !/^\d+(\.\d{1,2})?$/.test(text)) return null;
  const satang = Math.round(Number(text) * 100);
  return satang >= own.least && satang <= own.most ? satang : null;
}

export async function send(name, body = {}) {
  if (shop.asking) return;
  shop.asking = true;
  shop.message = null;
  const answer = await fetchNui(name, body);
  if (!answer?.ok) shop.asking = false;
}

export function openLink(url) {
  if (typeof window.invokeNative === "function") window.invokeNative("openUrl", url);
  else if (!inGame) window.open(url, "_blank", "noopener");
}

export function copy(text) {
  const box = document.createElement("textarea");
  box.value = text;
  box.style.position = "fixed";
  box.style.opacity = "0";
  document.body.appendChild(box);
  box.select();
  const done = document.execCommand("copy");
  box.remove();
  return done;
}
