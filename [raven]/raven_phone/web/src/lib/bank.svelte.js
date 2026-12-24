import { amountText, mergeRows, shape } from "./money.js";
import { ask } from "./nui.js";
import { can, goHome, notify, phone, say, t } from "./phone.svelte.js";

export const bank = $state({ accounts: null, recent: [], sign: "", format: "", note: 60, phones: true, sends: true, typed: true, signs: false, envelope: null, schedule: null, waits: null, page: 25, at: null, failed: null, stale: false });
// The history of each account: { rows, more, stale }
export const books = $state({});
let turn = 0;
let going = false;
const reading = new Set();
// Accounts that changed while their history was on its way
const missed = new Set();

export function forgetBank() {
  turn += 1;
  going = false;
  reading.clear();
  missed.clear();
  Object.assign(bank, { accounts: null, recent: [], waits: null, at: null, failed: null, stale: false });
  for (const key of Object.keys(books)) delete books[key];
}

export const money = (n, sign = bank.sign) => `${sign}${amountText(n)}`;
export const account = (number) => shape(number, bank.format);
export const nameOf = (a) => a.name || a.label || t("bank_account");
export const byNumber = (number) => bank.accounts?.find((a) => a.number === number);

// The bank answers with a number for the text. It is money, only these count something
const COUNTS = ["bank_wrong_numbers", "bank_schedule_most", "bank_envelope_shares", "bank_envelope_day"];
export const whyText = (why, extra) => t(why, typeof extra === "number" ? (COUNTS.includes(why) ? extra : money(extra)) : "");
export const dateOf = (at) => new Date(at * 1000).toLocaleDateString(t("date_locale"), { day: "numeric", month: "short" });

const or = (v) => (v === false || v === undefined ? null : v);
const readWait = ([id, kind, number, amount, who, me, other, people, person, every, note, till]) => ({ id, kind, number, amount, who: or(who), me, other: or(other), people: or(people), person: or(person), every: or(every), note: or(note), till });

export async function loadBank() {
  if (going) return;
  const mine = turn;
  going = true;
  bank.stale = false;
  const { value, why, extra } = await ask("bank", "look");
  if (mine !== turn) return;
  going = false;
  if (bank.stale) loadBank();
  if (why) {
    if (bank.accounts) say(whyText(why, extra), true);
    else bank.failed = whyText(why, extra);
    return;
  }
  const { accounts, recent, sign, format, note, phones, page, sends, typed, signs, envelope, schedule, approvals } = value;
  const list = Array.isArray(accounts) ? accounts : [];
  Object.assign(bank, {
    accounts: list.map(([number, name, label, color, balance]) => ({ number, name: name || null, label: label || null, color: /^#[0-9a-f]{6}$/i.test(color) ? color : "#0aaffb", balance: balance === false ? null : balance })),
    recent: (Array.isArray(recent) ? recent : []).map(([number, person]) => ({ number, person: person || null })),
    sign: sign || "", format: format || "", note: note || 60, phones, page, sends: sends !== false, typed: typed !== false, signs: signs === true, envelope: envelope || null, schedule: schedule || null, waits: approvals ? (Array.isArray(approvals) ? approvals : []).map(readWait) : null, failed: null,
  });
  if (!byNumber(bank.at)) bank.at = bank.accounts[0]?.number || null;
}

const read = ([id, at, kind, amount, after, note, number, person, fee, place]) => ({ id, at, kind, amount, after: after === false ? null : after, note: note || null, number: number || null, person: person || null, fee: fee === false ? null : fee, place: place || null });

export async function readBook(number, further = false) {
  if (!number || reading.has(number)) return;
  const book = books[number];
  if (further && (!book?.rows || !book.more)) return;
  const mine = turn;
  reading.add(number);
  if (book) book.stale = false;
  const last = further ? book.rows[book.rows.length - 1].id : null;
  const { value, why, extra } = await ask("bank", "past", number, last);
  if (mine !== turn) return;
  reading.delete(number);
  if (missed.delete(number)) queueMicrotask(() => readBook(number));
  if (why) {
    if (!books[number]?.rows) books[number] = { rows: null, more: false, failed: whyText(why, extra) };
    else {
      if (further) books[number].more = false;
      say(whyText(why, extra), true);
    }
    return;
  }
  const rows = (Array.isArray(value) ? value : []).map(read);
  const full = rows.length >= bank.page;
  if (further) Object.assign(books[number], { rows: [...books[number].rows, ...rows], more: full });
  else {
    const old = books[number]?.rows || [];
    const all = mergeRows(rows, old);
    books[number] = { rows: all, more: all.length > rows.length ? books[number].more : full, stale: false };
  }
}

function changed(number) {
  if (reading.has(number)) missed.add(number);
  else if (books[number]) books[number].stale = true;
}

// Nothing is told to a phone that is put away, so everything is read again when it is back
export function reopen() {
  for (const number of Object.keys(books)) changed(number);
  loadBank();
}

export const lookUp = (from, to, amount) => ask("bank", "who", from, to.by, to.value, amount || null);

// Whether the bank takes orders from a phone at all
export const canPay = () => can("transfer") && bank.sends;

// Whatever moves money: request asks the server
export async function settle(from, request) {
  const { value, why, extra } = await request();
  if (why) return { why, text: whyText(why, extra) };
  const [id, pending, fee, message, body] = value;
  bank.stale = true;
  changed(from);
  return { id, pending, fee, message, body };
}
// seen is the account that was shown, the shop of a player may take the money to another one by now
export const pay = (from, to, amount, note, ref, seen) => settle(from, () => ask("bank", "pay", from, to.by, to.value, amount, note, ref, to.by === "shop" ? seen : null));

// The sign of a shop next to the player
export const canSign = () => canPay() && can("signs") && bank.signs;
export async function nearSign() {
  const { value } = await ask("bank", "sign");
  const [one] = Array.isArray(value) ? value : [];
  return one ? { by: "sign", place: one[0], name: one[1] || t("scan_shop"), person: or(one[2]), amount: or(one[3]) } : null;
}

// Transfers that repeat. The bank knows no reference for them, so one without an answer is never sent again by itself
export async function repeat(from, to, amount, note, every, times) {
  const { value, why, extra } = await ask("bank", "again", from, to.by, to.value, amount, every, times, note);
  if (why) return unsure(why) ? { why: "bank_repeat_unknown", text: t("bank_repeat_unknown") } : { why, text: whyText(why, extra) };
  bank.stale = true;
  changed(from);
  return { id: value[0], pending: value[1], next: value[3], own: from };
}
export async function repeatsOf(number) {
  const { value, why, extra } = await ask("bank", "repeats", number);
  if (why) return { why: whyText(why, extra) };
  return { rows: (Array.isArray(value) ? value : []).map(([id, amount, to, person, who, mine, every, due, times, misses, note]) => ({ id, amount, number: to, person: or(person), who: or(who), mine, every, due, times: or(times), misses: or(misses), note: or(note) })) };
}
export const stopRepeat = (id) => ask("bank", "stop", id);

// Yes or no to what waits for a second person
export async function judge(id, yes) {
  const { why, extra } = await ask("bank", "judge", id, yes);
  bank.stale = true;
  if ((!why || GONE.includes(why)) && bank.waits) bank.waits = bank.waits.filter((w) => w.id !== id);
  return why ? { why, text: whyText(why, extra) } : {};
}
const GONE = ["bank_approval_gone", "bank_approval_over", "bank_approval_lost"];

const UNKNOWN = ["no_answer", "failed", "bank_database"];
// After these nobody knows whether the money left, so the next try has to be the same payment
export const unsure = (why) => UNKNOWN.includes(why);
// Nothing went wrong, a second person has to confirm it. Sent again it would be another payment
export const waits = (why) => why === "bank_approval_asked";
export const newRef = () => Array.from({ length: 3 }, () => Math.random().toString(36).slice(2, 9).padEnd(7, "0")).join("");

export function onBank([number, kind, amount, after, person, note, tell, sign], has) {
  const mine = byNumber(number);
  if (mine) {
    if (after !== false) mine.balance = after;
    bank.stale = true;
  }
  changed(number);
  if (!tell || !has || (phone.app === "bank" && phone.shown && !phone.locked)) return;
  const sum = money(amount, sign || bank.sign);
  const text = person ? t(amount > 0 ? "bank_from_person" : "bank_to_person", person) : note || t(`bank_kind_${kind}`);
  notify({ app: "bank", title: t(amount > 0 ? "bank_came" : "bank_went", sum), text, page: "account", data: { number } });
}

export function onBanks(on) {
  if (!on && phone.app === "bank") goHome();
  if (!on) phone.opened = phone.opened.filter((id) => id !== "bank");
  phone.bank = on;
  // Another season or other rules, the bank tells when it is asked
  phone.wraps = null;
  forgetBank();
}
