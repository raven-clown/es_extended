import { account, bank, byNumber, money, nameOf } from "./bank.svelte.js";
import { loadChats, written } from "./chats.svelte.js";
import { isPayable, readCard, readDue, renew, sumOf, timeLeft } from "./due.js";
import { mergeRows } from "./money.js";
import { ask } from "./nui.js";
import { can, complain, duesApp, goHome, notify, phone, say, t } from "./phone.svelte.js";
import { DUE } from "./talk.js";

// Bills of agencies and jobs. list is what is open, past what is over
export const dues = $state({ list: null, past: null, more: false, sources: [], can: {}, page: 20, failed: null, later: 0, loading: false, stale: false, seen: false });
// { [message]: a bill in a chat }, false for one that is gone
export const dueCards = $state({});
let turn = 0;
let going = false;
let reading = false;
const wanted = new Map();
const AT_ONCE = 20;

export function forgetDues() {
  turn += 1;
  going = reading = false;
  wanted.clear();
  Object.assign(dues, { list: null, past: null, more: false, sources: [], can: {}, failed: null, later: 0, loading: false, stale: false });
  for (const key of Object.keys(dueCards)) delete dueCards[key];
}

export const openSum = () => sumOf(dues.list || []);
export const kindText = (bill) => t(`due_kind_${bill.kind}`);
export const fromText = (bill) => bill.label || (bill.kind === "invoice" && bill.issuer) || kindText(bill);
export const aboutText = (bill) => bill.reasons[0]?.label || bill.note || kindText(bill);
export function leftText(until) {
  const left = timeLeft(until, phone.now);
  if (!left) return t("due_now");
  if (left.days) return t("due_days", left.days, left.hours);
  if (left.hours) return t("shop_time", left.hours, left.minutes);
  return t("shop_minutes", left.minutes);
}
// Cash, the main account, or the number of another account
export function sourceOf(source) {
  if (source.id === "any") return { icon: "bank", name: t("due_from_any"), text: "" };
  if (source.id === "money" || source.id === "bank") return { icon: source.id === "money" ? "cash" : "bank", name: t(`due_from_${source.id}`), text: "" };
  const known = byNumber(source.id);
  return { icon: "bank", name: source.name || (known ? nameOf(known) : account(source.id)), text: source.name || known ? account(source.id) : "" };
}

export async function loadDues() {
  if (going) return;
  const mine = turn;
  going = dues.loading = true;
  dues.stale = false;
  const { value, why } = await ask("billing", "look");
  if (mine !== turn) return;
  going = dues.loading = false;
  if (why) {
    if (dues.list) complain(why);
    else dues.failed = t(why);
    if (why === "due_not_ready") dues.later += 1;
    return;
  }
  const now = Date.now();
  const fresh = (Array.isArray(value.bills) ? value.bills : []).map((raw) => readDue(raw, now));
  const sources = (Array.isArray(value.sources) ? value.sources : []).map(([id, name, balance]) => ({ id, name: name || null, balance: balance === false ? null : balance }));
  const allowed = value.can || {};
  Object.assign(dues, { list: renew(dues.list || [], fresh), sources, can: allowed, page: value.page || 20, failed: null });
  if (allowed.sign && !bank.accounts) bank.sign = allowed.sign;
  if (phone.dues) Object.assign(phone.dues, { pair: allowed.pair === true, group: allowed.group === true });
  if (dues.stale) loadDues();
}

export async function loadPast(further = false) {
  if (reading || !dues.can.history || (further && !dues.more)) return;
  const mine = turn;
  reading = true;
  const old = dues.past || [];
  const { value, why } = await ask("billing", "past", further ? old.at(-1)?.id : null);
  if (mine !== turn) return;
  reading = false;
  if (why) {
    dues.more = false;
    dues.past = old;
    return complain(why);
  }
  const now = Date.now();
  const fresh = (Array.isArray(value) ? value : []).map((raw) => readDue(raw, now));
  const full = fresh.length >= dues.page;
  if (further) Object.assign(dues, { past: [...old, ...fresh], more: full });
  else {
    const all = mergeRows(renew(old, fresh), old);
    Object.assign(dues, { past: all, more: all.length > fresh.length ? dues.more : full });
  }
}

export async function reopenDues() {
  if (!can("billing") || !phone.dues) return;
  await loadDues();
  if (dues.past) loadPast();
}

const UNKNOWN = ["no_answer", "failed", "due_database"];
// Nobody knows whether the money left, so the next try has to be the same payment
export const unsureDue = (why) => UNKNOWN.includes(why);

// Takes something off a bill at once, the server is asked again right after
function settleOne(bill, paid) {
  bill.owed = Math.max(0, bill.owed - paid);
  if (!bill.owed) {
    bill.state = "paid";
    bill.until = null;
    bill.closed = Math.floor(Date.now() / 1000);
  }
}

// bill is null for all of them
export async function payDue(bill, amount, from, ref) {
  const before = bill?.owed;
  const all = openSum();
  const { value, why } = await ask("billing", "pay", bill?.id, amount, from, ref);
  if (why) return { why, text: t(why) };
  const [paid, waits] = value;
  bank.stale = true;
  if (!waits) {
    // The news of the bill may be here before this answer
    if (bill) settleOne(bill, Math.max(0, paid - (before - bill.owed)));
    else if (paid >= all) for (const one of dues.list) if (isPayable(one)) settleOne(one, one.owed);
  }
  dues.stale = true;
  return { paid, waits };
}

export async function answerDue(bill, yes) {
  const { why } = await ask("billing", "answer", bill.id, yes);
  if (why) return complain(why), false;
  bill.state = yes ? "open" : "declined";
  dues.stale = true;
  say(t(yes ? "due_said_yes" : "due_said_no"));
  return true;
}

// target is the number of a chat, or a phone number as text
export async function sendDue(target, bill) {
  const { value, why } = await ask("billing", "send", target, bill.id);
  if (why) return complain(why), false;
  const [chat, message, body] = value;
  if (typeof target === "number") written(chat, message, DUE, body);
  else loadChats();
  say(t("due_sent"));
  return true;
}

export function needDue(room, message) {
  if (!wanted.has(room)) wanted.set(room, new Set());
  const list = wanted.get(room);
  if (!list.size) setTimeout(() => readCards(room, list), 20);
  list.add(message);
}

async function readCards(room, list) {
  const mine = turn;
  wanted.delete(room);
  const all = [...list];
  for (let i = 0; i < all.length; i += AT_ONCE) {
    const part = all.slice(i, i + AT_ONCE);
    const { value, why } = await ask("billing", "cards", room, part);
    if (mine !== turn) return;
    if (why) continue;
    const got = new Map((Array.isArray(value) ? value : []).map((raw) => [raw[0], readCard(raw)]));
    for (const message of part) dueCards[message] = got.get(message) || false;
  }
}

export async function coverDue(room, message, amount, from, ref) {
  const { value, why } = await ask("billing", "cover", room, message, amount, from, ref);
  if (why) {
    if (why === "due_bill_over" || why === "due_bill_gone") needDue(room, message);
    return { why, text: t(why) };
  }
  const [paid, waits, card] = value;
  bank.stale = dues.stale = true;
  if (card) dueCards[message] = readCard(card);
  else needDue(room, message);
  return { paid, waits };
}

export function onDueCard([raw]) {
  const card = readCard(raw);
  if (card.message in dueCards) dueCards[card.message] = card;
}

export function onDue([what, id, amount, label, name, tell, sign, inBank], has) {
  if (!phone.booted && tell) {
    phone.dues ||= {};
    phone.bank = inBank === true;
    if (sign) bank.sign = sign;
  }
  const bill = dues.list?.find((one) => one.id === id);
  if (bill && what === "cancelled") Object.assign(bill, { state: "cancelled", until: null });
  else if (bill && what === "changed") Object.assign(bill, amount > 0 ? { owed: amount } : { owed: 0, state: "paid", until: null });
  dues.stale = true;
  const seeing = dues.seen && phone.shown && !phone.locked;
  if (!tell || !has || (seeing && what !== "covered")) return;
  const sum = money(amount);
  const text = what === "covered" ? t("due_covered_text", sum, label || t("dues")) : label || "";
  notify({ app: duesApp(), title: what === "covered" ? t("due_covered", name || t("due_payer_other")) : t(`due_${what}`, sum), text, page: "dues", data: { id }, tag: `due${id}` });
}

export function onDues(on) {
  phone.dues = on;
  if (!on && phone.app === "bills") goHome();
  if (!on) phone.opened = phone.opened.filter((id) => id !== "bills");
  forgetDues();
  // A page that is open reads them again
  dues.stale = !!on;
}
