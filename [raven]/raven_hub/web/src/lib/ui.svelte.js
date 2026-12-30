import { fetchNui, inGame } from "./nui.js";
import { fill } from "./format.js";
import { cardsOf, clockOf, orderOf, pagesOf } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  locale: {},
  city: "",
  key: "",
  id: 0,
  side: "center",
  images: {},
  items: "",
  services: [],
  profile: false,
  seconds: 0,
  every: 30,
  has: {},
  report: { least: 5, most: 300 },
  parts: { me: {}, rail: [], categories: [], settings: [], banners: [], events: [], news: [] },
  page: null,
  at: "home",
  since: 0,
  now: 0,
  again: 0,
  order: [],
  face: "",
  draft: "",
  word: null,
});

export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const say = (key, ...args) => fill(t(key), ...args);

const list = (value) => (Array.isArray(value) ? value : []);

export const passed = () => Math.max(0, Math.floor((ui.now - ui.since) / 1000));

export function setPage(raw) {
  if (!raw) return;
  ui.page = { ...raw, duty: list(raw.duty), battles: list(raw.battles), rewards: raw.rewards ? { ...raw.rewards, list: list(raw.rewards.list) } : null };
  ui.since = ui.now = performance.now();
}

export function setParts(raw) {
  const parts = raw ?? {};
  ui.parts = {
    me: parts.me ?? {},
    rail: list(parts.rail),
    categories: list(parts.categories).map((page) => ({ ...page, buttons: list(page.buttons) })),
    settings: list(parts.settings),
    banners: list(parts.banners),
    events: list(parts.events),
    news: list(parts.news),
    battles: parts.battles && !Array.isArray(parts.battles) ? parts.battles : null,
  };
  ui.again = performance.now() + (Number(parts.again) || 0) * 1000;
}

export const cards = () => cardsOf(ui.parts.events, ui.page?.battles, ui.parts.battles, clockOf(ui.page, passed()), passed(), list(ui.locale.days));

// What the front page has. Without any of it the first page with buttons takes its place
export const overview = () => ({ side: ui.profile !== false || ui.page?.players != null || ui.services.length > 0 || ui.has.rewards === true, banners: ui.parts.banners.length > 0, events: ui.has.events === true });
export const pages = () => {
  const has = overview();
  return pagesOf(ui.parts, { overview: has.side || has.banners });
};

export function turn(name) {
  const all = pages();
  if (all.includes(name)) ui.at = name;
  else if (name === "home") ui.at = all[0] ?? "home";
}

export function load(msg) {
  const words = msg.words ?? {};
  Object.assign(ui, {
    locale: words.locale ?? {},
    city: String(words.city ?? ""),
    key: String(words.key ?? ""),
    id: words.id ?? 0,
    side: words.look?.side ?? "center",
    images: words.images ?? {},
    items: String(words.items ?? ""),
    services: list(words.services),
    profile: words.profile ?? false,
    seconds: Number(words.seconds) || 0,
    every: Math.max(10, Number(words.every) || 30),
    has: { ...words.has },
    report: { least: 5, most: 300, ...words.report },
    face: "",
    word: null,
  });
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, Number(words.look?.scale) || 1))));
  setParts(msg.parts);
  setPage(msg.page);
  ui.order = orderOf(cards());
  ui.at = "home";
  turn("home");
  if (msg.at) turn(msg.at);
}

export async function ask(name, body = {}) {
  const answer = inGame ? await fetchNui(name, body) : await (mock.answer?.(name, body) ?? { ok: false });
  return answer ?? { ok: false };
}

let looking = false;

export async function look() {
  if (looking) return;
  looking = true;
  const answer = await ask("look");
  looking = false;
  if (answer.ok && ui.shown) setPage(answer.page);
}

let wordTimer = 0;

export function tell(text) {
  if (!text || ui.closing) return;
  clearTimeout(wordTimer);
  ui.word = { text };
  wordTimer = setTimeout(() => (ui.word = null), 4500);
}

export async function press(id) {
  const answer = await ask("press", { id });
  if (answer.ok && answer.at) turn(answer.at);
  else if (!answer.ok) tell(answer.text);
}

export function picturesOf(thing) {
  const name = String(thing.name ?? "");
  if (!ui.items || !name || (thing.kind !== "item" && thing.kind !== "weapon" && thing.kind !== "account")) return [];
  const slash = ui.items.endsWith("/") ? "" : "/";
  return [...new Set([name, name.toLowerCase()])].map((file) => `${ui.items}${slash}${encodeURIComponent(file)}.png`);
}
