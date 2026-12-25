import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { merge, sources } from "./rules.js";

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
  plan: null,
  letters: 200,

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

export const bill = (raw) => ({ ...raw, lines: list(raw.lines), until: raw.argue ? performance.now() + raw.argue * 1000 : 0 });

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
  ui.letters = Number(msg.letters) || 200;
  if (msg.screen === "admin") {
    ui.page = { ...msg, agencies: list(msg.agencies), writers: msg.writers ? list(msg.writers) : null, rules: msg.rules ?? {} };
    return;
  }
  if (msg.screen === "office") {
    ui.page = {
      ...msg, disputes: msg.disputes ? cases(msg.disputes) : null, debtors: msg.debtors ? list(msg.debtors) : null, income: msg.income ? list(msg.income) : null,
      writers: msg.writers ? list(msg.writers) : null, more: msg.more === true, judge: msg.judge === true,
    };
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
  ui.plan = msg.plan || null;
  ui.read = performance.now();
  ui.now = ui.read;
}

const cases = (rows) => list(rows).map((row) => ({ ...row, lines: list(row.lines) }));

export function setCases(msg) {
  if (ui.screen === "office" && ui.page) ui.page.disputes = cases(msg.disputes);
}

const since = (seconds) => Math.max(0, (seconds ?? 0) - (ui.now - ui.read) / 1000);

export const leftOf = (row) => since(row.left);
export const argueLeft = (row) => Math.max(0, (row.until - ui.now) / 1000);
export const planLeft = () => since(ui.plan?.seconds);

export function places() {
  const list = sources(ui, { cash: t("cash"), bank: t("bank"), any: (first, second) => fill(t("any"), first, second) });
  return list.map((place) => ({ ...place, key: place.from ?? "any" }));
}

export function disputed(id) {
  ui.over = ui.over.map((row) => (row.id === id ? { ...row, until: 0, fight: "open" } : row));
}

let paging = false;

export async function moreDebtors() {
  if (paging || !ui.page?.more) return;
  paging = true;
  const page = ui.page;
  const answer = await call("debtors", { from: page.debtors.length });
  paging = false;
  if (!answer?.ok || ui.page !== page) return;
  const known = new Set(page.debtors.map((row) => row.uid));
  page.debtors = [...page.debtors, ...list(answer.rows).filter((row) => !known.has(row.uid))];
  page.more = answer.more === true;
}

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
