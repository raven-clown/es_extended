import { fetchNui, inGame } from "./nui.js";
import { num } from "./format.js";
import { merge } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  screen: "bills",
  locale: {},
  months: [],
  currency: "$",
  idle: null,
  look: { scale: 1, side: "center" },
  busy: false,
  now: 0,

  bills: [],
  read: 0,
  cash: 0,
  bank: 0,
  over: [],
  more: false,
  accounts: [],
  order: [],
  rules: {},

  page: null,
  people: [],
  apart: {},
});

export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const money = (n) => `${ui.currency}${num(n)}`;
const list = (value) => (Array.isArray(value) ? value : []);

export function call(name, body = {}) {
  return inGame ? fetchNui(name, body) : (mock.answer?.(name, body) ?? { ok: false });
}

export async function send(name, body) {
  if (ui.busy) return { ok: false };
  ui.busy = true;
  const answer = await call(name, body);
  ui.busy = false;
  return answer ?? { ok: false };
}

const bill = (raw) => ({ ...raw, lines: list(raw.lines) });

export function words(msg) {
  ui.locale = msg.locale ?? ui.locale;
  ui.months = list(msg.months);
  ui.currency = msg.currency ?? "$";
  const scale = Number(msg.look?.scale) || 1;
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, scale))));
}

export function load(msg) {
  words(msg);
  ui.screen = msg.screen;
  ui.look = msg.look ?? {};
  ui.idle = msg.idle ?? null;
  ui.busy = false;
  ui.now = performance.now();
  if (msg.screen === "pad") {
    ui.page = { ...msg, templates: list(msg.templates), kinds: list(msg.kinds) };
    ui.people = [];
    ui.apart = {};
    return;
  }
  setBills(msg);
  ui.over = list(msg.over).map(bill);
  ui.more = msg.more === true;
  ui.accounts = list(msg.accounts);
  ui.order = list(msg.order);
  ui.rules = msg.rules ?? {};
}

export function setBills(msg) {
  ui.bills = list(msg.bills).map(bill);
  ui.cash = msg.cash ?? 0;
  ui.bank = msg.bank ?? 0;
  ui.read = performance.now();
  ui.now = ui.read;
}

export const leftOf = (row) => Math.max(0, (row.left ?? 0) - (ui.now - ui.read) / 1000);

let reading = false;

export async function readOver(older = false) {
  if (!ui.rules.history || reading || (older && !ui.more)) return;
  reading = true;
  const before = older ? (ui.over.at(-1)?.id ?? 0) : 0;
  const answer = await call("history", { before });
  reading = false;
  if (!answer?.ok) return;
  const known = ui.over.length;
  ui.over = merge(ui.over, list(answer.rows).map(bill));
  if (older || !known) ui.more = answer.more === true;
}
