import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { held } from "./pieces.svelte.js";
import { toneOf } from "./rules.js";
import { picturesOf as namesOf } from "./uses.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  screen: "shop",
  title: "",
  locale: {},
  months: [],
  currency: "$",
  idle: null,
  side: "center",
  rules: {},
  images: "",
  cars: {},
  logos: "",
  busy: false,

  goods: [],
  categories: [],
  cash: 0,
  bank: 0,
  pay: {},
  tax: 0,
  bag: { weight: 0, max: null, have: new Map() },
  lines: 20,

  gangs: [],
  gang: null,
  page: null,
});

export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const say = (key, ...args) => fill(t(key), ...args);
export const money = (n) => `${ui.currency}${num(n)}`;
// The name of a title in a second language, for servers that have one
export const second = (key) => ui.locale.second?.[key] || "";
export const things = (n) => (ui.locale.things ? say(n === 1 ? "thing" : "things", num(n)) : "");
export const tickets = (n) => say(n === 1 ? "ticket" : "tickets", num(n));

const list = (value) => (Array.isArray(value) ? value : []);

export const gangNow = () => ui.gangs.find((gang) => gang.id === ui.gang) ?? ui.gangs[0] ?? {};
export const toneNow = () => toneOf(gangNow().color);

export async function send(name, body = {}) {
  if (ui.busy) return { ok: false, busy: true };
  ui.busy = true;
  const answer = inGame ? await fetchNui(name, body) : await (mock.answer?.(name, body) ?? { ok: false });
  ui.busy = false;
  return answer ?? { ok: false };
}

function pageOf(raw) {
  if (ui.screen === "rewards") return list(raw);
  if (ui.screen !== "welfare") return null;
  return { ...raw, levels: list(raw?.levels).map((level) => ({ ...level, goods: list(level.goods) })), store: list(raw?.store), names: list(raw?.names) };
}

export function load(msg) {
  const look = msg.look ?? {};
  Object.assign(ui, {
    screen: msg.screen,
    title: msg.title ?? "",
    locale: msg.locale ?? {},
    months: list(msg.months),
    currency: msg.currency ?? "$",
    idle: msg.idle ?? null,
    side: look.side ?? "center",
    rules: msg.rules && typeof msg.rules === "object" ? msg.rules : {},
    images: String(msg.images ?? ""),
    cars: msg.cars ?? {},
    logos: String(msg.logos ?? ""),
    busy: false,
    goods: list(msg.goods),
    categories: list(msg.categories),
    cash: msg.cash ?? 0,
    bank: msg.bank ?? 0,
    pay: msg.pay ?? {},
    tax: Number(msg.tax) || 0,
    lines: Number(msg.lines) || 20,
  });
  setBag(msg.bag);
  setGangs(msg);
  const scale = Number(look.scale) || 1;
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, scale))));
}

export function setMoney(msg) {
  ui.cash = msg.cash ?? 0;
  ui.bank = msg.bank ?? 0;
}

export function setBag(bag) {
  ui.bag = { weight: Number(bag?.weight) || 0, max: bag?.max ?? null, have: new Map(list(bag?.have)) };
}

export function setGangs(msg) {
  ui.gangs = list(msg.gangs);
  ui.gang = msg.gang ?? null;
  ui.page = pageOf(msg.page);
}

export function picturesOf(thing) {
  const car = thing.kind === "vehicle";
  const folder = car ? String(ui.cars?.path ?? "") : ui.images;
  const name = String(thing.name ?? "");
  if (!folder || !name) return [];
  const slash = folder.endsWith("/") ? "" : "/";
  const ext = car ? (ui.cars?.ext ?? ".png") : ".png";
  const names = thing.kind === "item" ? namesOf(held.pieces, name) : [name];
  return [...new Set(names.flatMap((file) => [file, file.toLowerCase()]))].map((file) => `${folder}${slash}${encodeURIComponent(file)}${ext}`);
}

export function amountText(thing) {
  if (thing.kind === "account") return money(thing.count);
  const parts = [];
  if (thing.count > 1) parts.push(say("pack", num(thing.count)));
  if (thing.ammo) parts.push(say("ammo", num(thing.ammo)));
  return parts.join(", ");
}
