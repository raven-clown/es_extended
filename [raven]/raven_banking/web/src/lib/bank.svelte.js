import { untrack } from "svelte";
import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { short } from "./graph.js";
import { pinnedAfter } from "./recipients.js";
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
  invites: [],
  features: {},
  rights: { list: [], sets: [], out: 0, people: 0 },
  people: {},
  events: {},
  schedules: {},
  approvals: [],
  view: "history",
  payee: null,
  slip: null,
  slips: [],
  pins: null,
});

export const mock = { answer: null };

export function t(key) {
  return bank.locale[key] ?? key;
}

export const money = (n) => `${bank.currency}${num(n)}`;
export const tight = (n, most) => (n >= most ? `${bank.currency}${short(n)}` : money(n));

export function dateOf(at) {
  const day = new Date(at * 1000);
  return `${day.getDate()} ${bank.months[day.getMonth()] ?? day.getMonth() + 1}`;
}

export function call(name, body = {}) {
  return inGame ? fetchNui(name, body) : mock.answer?.(name, body) ?? { ok: false };
}

export function chosen() {
  return bank.accounts.find((account) => account.number === bank.chosen) ?? bank.accounts[0];
}

export function load(msg) {
  for (const key of ["screen", "title", "colors", "kinds", "rules", "locale", "months", "currency", "format", "nameMost", "noteMost", "most", "cash", "features", "rights"]) {
    if (msg[key] !== undefined) bank[key] = msg[key];
  }
  for (const key of ["colors", "kinds", "months"]) if (!Array.isArray(bank[key])) bank[key] = [];
  bank.quick = Array.isArray(msg.quick) ? msg.quick : [];
  bank.idle = msg.idle ?? null;
  bank.payee = msg.payee ?? null;
  bank.slip = null;
  bank.slips = Array.isArray(msg.slips) ? msg.slips : [];
  bank.pins = null;
  bank.accounts = Array.isArray(msg.accounts) ? msg.accounts : [];
  bank.invites = Array.isArray(msg.invites) ? msg.invites : [];
  bank.approvals = Array.isArray(msg.approvals) ? msg.approvals : [];
  if (!Array.isArray(bank.rights.sets)) bank.rights.sets = [];
  bank.chosen = bank.accounts[0]?.number ?? null;
  bank.view = "history";
  bank.people = {};
  bank.events = {};
  bank.schedules = {};
  bank.history = {};
  bank.busy = false;
}

export function setAccounts(msg) {
  const before = new Map(bank.accounts.map((account) => [account.number, account.balance]));
  const was = bank.chosen;
  bank.accounts = Array.isArray(msg.accounts) ? msg.accounts : [];
  bank.cash = msg.cash ?? bank.cash;
  if (Array.isArray(msg.invites)) bank.invites = msg.invites;
  if (Array.isArray(msg.approvals)) bank.approvals = msg.approvals;
  else if (msg.approvals) bank.approvals = [];
  if (msg.kinds) bank.kinds = Array.isArray(msg.kinds) ? msg.kinds : [];
  if (!bank.accounts.some((account) => account.number === bank.chosen)) bank.chosen = bank.accounts[0]?.number ?? null;
  for (const { number, balance } of bank.accounts) {
    if (!bank.history[number] || !before.has(number) || (balance != null && before.get(number) === balance)) continue;
    if (number === bank.chosen && number === was) read(number);
    else delete bank.history[number];
  }
  look();
}

function store(place, number, name, shape) {
  const mine = ++turn;
  bank[place][number] ??= { ...shape, ready: false, error: null, turn: 0 };
  const book = bank[place][number];
  book.turn = mine;
  return call(name, { number }).then((answer) => {
    if (book.turn !== mine || (!answer?.ok && book.ready && !book.error)) return;
    book.error = answer?.ok ? null : (answer?.text ?? null);
    if (answer?.ok) for (const key of Object.keys(shape)) book[key] = Array.isArray(shape[key]) ? (Array.isArray(answer[key]) ? answer[key] : []) : (answer[key] ?? null);
    book.ready = true;
  });
}

export const readPeople = (number) => store("people", number, "members", { rows: [], grades: [], give: null });
export const readEvents = (number) => store("events", number, "log", { rows: [] });

export const readSchedules = (number) => store("schedules", number, "schedules", { rows: [] });

export function tabsOf(account) {
  const shared = bank.rules.members && account?.many;
  const repeats = bank.features.schedule && bank.rules.transfer && account && (!account.can || account.can.transfer || account.can.history);
  return [bank.rules.history && "history", repeats && "schedules", shared && account.can?.people && "members", shared && account.can?.history && "events"].filter(Boolean);
}

export function viewOf(account) {
  const tabs = tabsOf(account);
  return tabs.includes(bank.view) ? bank.view : (tabs[0] ?? null);
}

export function look() {
  const account = chosen();
  const view = viewOf(account);
  if (view === "members") readPeople(account.number);
  else if (view === "events") readEvents(account.number);
  else if (view === "schedules") readSchedules(account.number);
}

let turn = 0;

export async function read(number, more = false) {
  if (!bank.rules.history || !number) return;
  bank.history[number] ??= { rows: [], more: false, days: null, count: 0, today: 0, balance: null, ready: false, error: null, turn: 0, loading: false };
  const book = bank.history[number];
  if (more && (book.loading || !book.more)) return;
  const mine = ++turn;
  const had = bank.accounts.find((account) => account.number === number)?.balance ?? null;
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
  if (!more) Object.assign(book, { days: answer.days ?? null, count: answer.count ?? 0, today: answer.today ?? 0, balance: rows.length ? (rows[0].after ?? null) : had });
  book.ready = true;
}

export function want(number) {
  if (!number) return;
  const book = bank.history[number];
  untrack(() => {
    if (!book || (book.error && !book.loading)) read(number);
  });
}

export async function send(name, body) {
  if (bank.busy) return { ok: false };
  bank.busy = true;
  const answer = await call(name, body);
  bank.busy = false;
  return answer?.asked ? { ...answer, ok: true } : (answer ?? { ok: false });
}

export async function pin(row, nick) {
  const answer = await call("favorite", { to: row.number, name: nick });
  if (answer?.ok) bank.pins = pinnedAfter(bank.pins ?? [], row, nick);
  return answer ?? { ok: false };
}

export function sumOf(action, amount, account = chosen()) {
  const rule = bank.rules[action] || {};
  const leaves = action !== "deposit";
  const known = account?.balance != null;
  const have = leaves ? (known ? account.balance : Infinity) : bank.cash;
  const hard = Math.min(bank.most, (leaves && (account?.once ?? account?.day)) || bank.most, (leaves && account?.day) || bank.most);
  const fee = feeOf(rule, amount);
  const why = leaves && account?.frozen != null ? "frozen" : problem(action, rule, amount, have, hard);
  const most = Math.min(hard, rule.most ?? hard);
  return { fee, why, most: why === "frozen" || have === Infinity ? 0 : mostOf(rule, have, hard), after: known ? afterwards(action, account.balance, amount, fee) : null, limit: why === "least" ? rule.least : why === "most" ? most : null };
}

export function whyText(sum, account = chosen()) {
  if (sum.why === "frozen") return account.frozen ? fill(t("frozen_why"), account.frozen) : t("frozen");
  if (!sum.why || sum.why === "empty") return "";
  if (sum.why === "least") return fill(t("least_once"), money(sum.limit));
  if (sum.why === "most") return fill(t("most_once"), money(sum.limit));
  return t(sum.why);
}
