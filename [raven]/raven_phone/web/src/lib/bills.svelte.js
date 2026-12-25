import { loadBank, bank, settle } from "./bank.svelte.js";
import { written } from "./chats.svelte.js";
import { ask } from "./nui.js";
import { can, complain, phone, say } from "./phone.svelte.js";
import { ACCOUNT, BILL, PAID } from "./talk.js";

export const WAITS = 0;
export const DONE = 1;
export const REFUSED = 2;

// { [id]: { owner, account, amount, note, closed, people: { [uid]: state } } }, false for one that was cleaned away
export const bills = $state({});
let wanted = new Set();
let turn = 0;
const AT_ONCE = 40;

export function forgetBills() {
  turn += 1;
  wanted = new Set();
  for (const key of Object.keys(bills)) delete bills[key];
}

// The cards on the screen ask one by one, the phone asks for all of them together
export function needBill(id) {
  if (id in bills || wanted.has(id)) return;
  wanted.add(id);
  if (wanted.size === 1) setTimeout(read, 20);
}

async function read() {
  const mine = turn;
  const all = [...wanted];
  for (let i = 0; i < all.length; i += AT_ONCE) {
    const part = all.slice(i, i + AT_ONCE);
    const { value, why } = await ask("bill", "look", part);
    if (mine !== turn) return;
    for (const id of part) wanted.delete(id);
    if (why) continue;
    for (const id of part) bills[id] = false;
    for (const [id, owner, account, amount, note, closed, people] of Array.isArray(value) ? value : []) bills[id] = { owner, account, amount, note: note || "", closed, people: Object.fromEntries(Array.isArray(people) ? people : []) };
  }
}

export function onBill([id, uid, state]) {
  const bill = bills[id];
  if (!bill) return;
  if (uid) bill.people[uid] = state;
  else bill.closed = true;
}

export const canMoney = () => phone.bank && phone.cfg.apps.some((app) => app.id === "bank" && app.enable !== false);
export const canSend = () => canMoney() && can("chatMoney") && can("transfer") && can("phoneNumber");

export async function readyBank() {
  if (!bank.accounts) await loadBank();
  if (bank.accounts?.length) return true;
  if (bank.failed) say(bank.failed, true);
  else complain("bank_none");
  return false;
}

export async function sendAccount(room, number) {
  const { value, why } = await ask("bill", "account", room.id, number);
  if (why) return complain(why);
  written(room.id, value[0], ACCOUNT, value[1]);
}

export async function askFor(room, account, amount, note, uids) {
  const { value, why } = await ask("bill", "make", room.id, account, amount, note, uids);
  if (why) return complain(why), false;
  written(room.id, value[0], BILL, value[1]);
  return true;
}

export const payBill = (id) => async (from) => {
  const got = await settle(from, () => ask("bill", "pay", id, from));
  if (!got.why && !got.pending) onBill([id, phone.me.uid, DONE]);
  return got;
};

export const sendMoney = (room, uid) => async (from, amount, note, ref) => {
  const got = await settle(from, () => ask("bill", "send", room.id, uid, from, amount, note, ref));
  if (got.message) written(room.id, got.message, PAID, got.body);
  return got;
};

export async function refuse(id) {
  const { why } = await ask("bill", "refuse", id);
  if (why) complain(why);
  else onBill([id, phone.me.uid, REFUSED]);
}

export async function takeBack(id) {
  const { why } = await ask("bill", "close", id);
  if (why) complain(why);
  else onBill([id, 0, 0]);
}
