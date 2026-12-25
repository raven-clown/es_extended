import { bank, lookUp, settle, whyText } from "./bank.svelte.js";
import { canMoney } from "./bills.svelte.js";
import { written } from "./chats.svelte.js";
import { ask } from "./nui.js";
import { can, phone, say } from "./phone.svelte.js";
import { ENVELOPE, readEnvelope, stateOf } from "./talk.js";

// { [message]: envelope }, false for one that is not there any more
export const envelopes = $state({});
const wanted = new Map();
// How often a message was asked for without an answer
const tries = new Map();
const TRIES = 6;
let turn = 0;
const AT_ONCE = 20;
const LATE = ["bank_envelope_empty", "bank_envelope_over"];

export function forgetEnvelopes() {
  turn += 1;
  wanted.clear();
  tries.clear();
  for (const key of Object.keys(envelopes)) delete envelopes[key];
}

// Before the bank was asked for the first time the start of the phone tells whether it has envelopes
export const canWrap = () => canMoney() && can("envelopes") && can("transfer") && (bank.accounts ? !!bank.envelope : phone.wraps);
// Whoever sent it may only open it where the bank says so
export const mayOpen = (one) => !one.own || !!bank.envelope?.own;
// What the bank takes for it, null when it does not say
export async function feeOf(from, amount) {
  const { value, why } = await lookUp(from, { by: "account", value: from }, amount);
  return why ? null : value[3];
}
export const stateNow = (one) => stateOf(one, phone.now);

export function needEnvelope(room, message, again = false) {
  if (!again && message in envelopes) return;
  if (!wanted.has(room)) wanted.set(room, new Set());
  const list = wanted.get(room);
  if (!list.size) setTimeout(() => read(room, list), 20);
  list.add(message);
}

async function read(room, list) {
  const mine = turn;
  wanted.delete(room);
  const all = [...list];
  for (let i = 0; i < all.length; i += AT_ONCE) {
    const part = all.slice(i, i + AT_ONCE);
    const { value, why } = await ask("envelope", "look", room, part);
    if (mine !== turn) return;
    if (why) {
      // The bank may only be away for a moment
      const open = part.filter((message) => !(message in envelopes) && (tries.get(message) || 0) < TRIES);
      for (const message of open) tries.set(message, (tries.get(message) || 0) + 1);
      setTimeout(() => mine === turn && open.forEach((message) => needEnvelope(room, message)), 5000);
      continue;
    }
    const got = new Map((Array.isArray(value) ? value : []).map((raw) => [raw[0], readEnvelope(raw)]));
    for (const message of part) envelopes[message] = got.get(message) || false;
  }
}

export function onEnvelope([room, message, left, state]) {
  const one = envelopes[message];
  if (!one) return;
  Object.assign(one, { left, state });
  // How much was in it is told once it is empty
  if (state === "empty" && one.amount === null) needEnvelope(room, message, true);
}

// Everybody who opened it
export async function peopleOf(room, message) {
  const mine = turn;
  const { value, why, extra } = await ask("envelope", "one", room, message);
  if (mine !== turn) return null;
  if (why) return { why: whyText(why, extra) };
  envelopes[message] = readEnvelope(value[0]);
  return { people: (Array.isArray(value[1]) ? value[1] : []).map(([name, amount, at, me, best]) => ({ name: name || "", amount: amount || null, at, me, best })) };
}

export async function openEnvelope(room, message) {
  const { value, why, extra } = await ask("envelope", "open", room, message);
  if (why) {
    say(whyText(why, extra), !LATE.includes(why));
    needEnvelope(room, message, true);
    return false;
  }
  const [amount, , card] = value;
  bank.stale = true;
  envelopes[message] = { ...(card ? readEnvelope(card) : envelopes[message]), mine: amount };
  return true;
}

export async function wrap(room, from, amount, { shares, random, wish, design }, ref) {
  const got = await settle(from, () => ask("envelope", "make", room.id, from, amount, shares, random, wish, design, ref));
  if (got.message) written(room.id, got.message, ENVELOPE, got.body);
  return got;
}
