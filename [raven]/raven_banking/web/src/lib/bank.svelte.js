import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { afterwards, feeOf, mostOf, problem } from "./rules.js";

export const bank = $state({
  shown: false,
  visible: false,
  closing: false,
  screen: "branch",
  title: "",
  accounts: [],
  cash: 0,
  chosen: null,
  quick: [],
  colors: [],
  kinds: [],
  rules: {},
  locale: {},
  months: [],
  currency: "$",
  format: "",
  idle: null,
  nameMost: 24,
  noteMost: 60,
  most: 1e9,
  busy: false,
  history: {},
});

export const mock = { answer: null };

export function t(key) {
  return bank.locale[key] ?? key;
}

export const money = (n) => `${bank.currency}${num(n)}`;

export function call(name, body = {}) {
  return inGame ? fetchNui(name, body) : mock.answer?.(name, body) ?? { ok: false };
}

export function chosen() {
  return bank.accounts.find((account) => account.number === bank.chosen) ?? bank.accounts[0];
}

export function load(msg) {
  for (const key of ["screen", "title", "quick", "colors", "kinds", "rules", "locale", "months", "currency", "format", "nameMost", "noteMost", "most", "cash"]) {
    if (msg[key] !== undefined) bank[key] = msg[key];
  }
  for (const key of ["quick", "colors", "kinds", "months"]) if (!Array.isArray(bank[key])) bank[key] = [];
  bank.idle = msg.idle ?? null;
  bank.accounts = Array.isArray(msg.accounts) ? msg.accounts : [];
  bank.chosen = bank.accounts[0]?.number ?? null;
  bank.history = {};
  bank.busy = false;
}

export function setAccounts(msg) {
  const before = new Map(bank.accounts.map((account) => [account.number, account.balance]));
  bank.accounts = Array.isArray(msg.accounts) ? msg.accounts : [];
  bank.cash = msg.cash ?? bank.cash;
  if (!bank.accounts.some((account) => account.number === bank.chosen)) bank.chosen = bank.accounts[0]?.number ?? null;
  for (const account of bank.accounts) {
    if (before.has(account.number) && before.get(account.number) !== account.balance && bank.history[account.number]) read(account.number);
  }
}

let turn = 0;

export async function read(number, more = false) {
  if (!bank.rules.history || !number) return;
  bank.history[number] ??= { rows: [], more: false, into: null, out: null, ready: false, error: null, turn: 0, loading: false };
  const book = bank.history[number];
  if (more && (book.loading || !book.more)) return;
  const mine = ++turn;
  book.turn = mine;
  book.loading = true;
  const answer = await call("history", { number, before: more ? book.rows.at(-1)?.id : undefined });
  if (book.turn !== mine) return;
  book.loading = false;
  if (!answer?.ok) {
    book.error = answer?.text ?? null;
    book.ready = true;
    return;
  }
  const rows = Array.isArray(answer.rows) ? answer.rows : [];
  book.error = null;
  book.rows = more ? [...book.rows, ...rows] : rows;
  book.more = answer.more === true;
  if (!more) Object.assign(book, { into: answer.into, out: answer.out });
  book.ready = true;
}

export async function send(name, body) {
  if (bank.busy) return { ok: false };
  bank.busy = true;
  const answer = await call(name, body);
  bank.busy = false;
  return answer ?? { ok: false };
}

export function sumOf(action, amount, account = chosen()) {
  const rule = bank.rules[action] || {};
  const have = action === "deposit" ? bank.cash : (account?.balance ?? 0);
  const fee = feeOf(rule, amount);
  const why = problem(action, rule, amount, have, bank.most);
  return { fee, why, most: mostOf(rule, have, bank.most), after: afterwards(action, account?.balance ?? 0, amount, fee), limit: why === "least" ? rule.least : why === "most" ? Math.min(bank.most, rule.most ?? bank.most) : null };
}

export function whyText(sum) {
  if (!sum.why || sum.why === "empty") return "";
  if (sum.why === "least") return fill(t("atm_least"), money(sum.limit));
  if (sum.why === "most") return fill(t("atm_most"), money(sum.limit));
  return t(sum.why);
}
