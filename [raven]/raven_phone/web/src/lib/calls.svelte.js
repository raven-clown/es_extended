import { ask, send } from "./nui.js";
import { complain, notify, phone, quietAt, say, t, tellNear, vibrates } from "./phone.svelte.js";
import { faceOf, loadPeople, nameOf, people, personOf } from "./people.svelte.js";
import { digits, ringsThrough } from "./rules.js";
import { buzz, hush, play, ringOn } from "./sound.js";
import { HIDDEN, OFF, SILENT, STILL } from "./work.js";

export const DIALING = 1;
export const RINGING = 2;
export const TALKING = 3;
export const HELD = 4;
const NOBODY = ["call_off", "call_busy", "call_nobody", "call_no_answer", "call_refused"];

// big: the calls fill the screen. Otherwise they are at the top of it, and open shows what can be done there
export const calls = $state({ now: [], big: true, open: false, history: null, trying: null });
let refused = new Set();
// When somebody rang the last time, for a second call while it is quiet
const rang = new Map();

// work: what is off for calls to the own service, see work.js
const read = ([id, state, ms, people, muted, service, speaker, work]) => ({
  id, state, since: Date.now() - ms, muted, service: service || null, speaker: speaker === true, work: work || 0,
  people: (Array.isArray(people) ? people : []).map(([uid, number, name, picture, leg, quiet]) => ({ uid, number: number || null, name: name || null, picture: picture || null, state: leg, muted: quiet })),
});

export const callName = (call) => {
  if (!call.people.length) return call.service ? t(`service_${call.service}`) : t("call_unknown");
  const names = call.people.map((p) => (p.number ? nameOf(p.number, p.name) : t("call_hidden")));
  return names.length > 2 ? t("call_more", names[0], names.length - 1) : names.join(", ");
};
export const callLetters = (call) => (call.people.length === 1 && !call.people[0].number ? "" : callName(call));
export const callFace = (call) => (call.people.length === 1 && call.people[0].number ? faceOf(call.people[0].number, call.people[0].picture) : null);

// Rings where everybody can see it. A call to the service without a banner only waits next to the camera
const loud = (c) => c.state === RINGING && !(c.work & (OFF | HIDDEN));
const main = $derived(calls.now.find(loud) || calls.now.find((c) => c.state === DIALING) || calls.now.find((c) => c.state === TALKING) || calls.now[0]);
export const front = () => main;
export const shows = () => calls.now.some(loud);
export const onScreen = () => calls.now.length > 0 && calls.big;
export const onTop = () => calls.now.length > 0 && !calls.big && (calls.open || loud(main));

function heard(call) {
  const number = call.people[0]?.number;
  const was = rang.get(number);
  if (!number || was?.id === call.id) return;
  if (rang.size > 50) rang.clear();
  rang.set(number, { id: call.id, at: Date.now(), second: !!was && Date.now() - was.at < phone.cfg.quiet.again * 60000 });
}
function rings(call) {
  if (!quietAt()) return true;
  const number = call.people[0]?.number;
  return ringsThrough(phone.settings.quiet, (number && personOf(number)) || null, !!rang.get(number)?.second);
}

let had = false;
let sounds = "";
// Also when the phone is made silent while it rings
export function tone(has = had) {
  had = has;
  const call = calls.now.find((c) => c.state === RINGING && !(c.work & OFF));
  const comes = !!call;
  const talks = calls.now.some((c) => c.state === TALKING);
  const waits = calls.now.some((c) => c.state === DIALING);
  const silent = !!phone.settings?.silent || (comes && (call.work & SILENT) > 0);
  const still = !vibrates() || (comes && (call.work & STILL) > 0);
  const next = comes && has && rings(call) ? (talks ? "knock" : "in") : waits && !comes && has && !silent ? "line" : null;
  const how = next ? `${next}${silent}${still}${phone.settings?.around !== false}` : "";
  if (how === sounds) return;
  const before = phone.tone;
  sounds = how;
  phone.tone = next;
  phone.calls = next === "in" && !(call.work & HIDDEN);
  const { tones, defaults, vibrate } = phone.cfg;
  const name = phone.settings?.call || defaults.call;
  if (next !== "knock" || before !== "knock") {
    if (next || !phone.ring) hush();
    if (next === "in" && !silent) ringOn(tones.rings, name, Math.max(phone.device.volume, 15));
    else if (next === "line") ringOn(tones.line, "wait", phone.device.volume);
    else if (next === "knock" && !silent) play(tones.pings, phone.settings?.ping, phone.device.volume);
    if ((next === "in" || next === "knock") && !still) buzz(vibrate, next === "in");
  }
  tellNear("call", next === "in" && !silent ? name : null);
}

export function onCalls({ calls: list, why, has }) {
  const before = calls.now;
  calls.now = (Array.isArray(list) ? list : []).map(read);
  const comes = calls.now.find((c) => c.state === RINGING);
  if (comes) heard(comes);
  if (calls.now.length) {
    // Who may ring while it is quiet is known once the contacts are here
    const known = !!people.list;
    loadPeople().then(() => !known && calls.now.length && tone(has));
  }
  else calls.open = false;
  // Somebody who uses the phone goes on with it, the call waits at the top
  if (comes && !before.some((c) => c.id === comes.id)) calls.big = loud(comes) ? !phone.shown || phone.locked || (before.length > 0 && calls.big) : before.length > 0 && calls.big;
  else if (!before.length) calls.big = true;
  for (const was of before) {
    if (was.state !== RINGING || refused.has(was.id) || calls.now.some((c) => c.id === was.id) || was.service || !has) continue;
    const name = callName(was);
    notify({ app: "calls", title: name, text: t("call_missed"), face: { name, picture: callFace(was) }, page: "past" });
  }
  if (!phone.shown) phone.peek = !!phone.ring || (!!comes && loud(comes) && has && phone.settings?.peek !== false && rings(comes));
  tone(has);
  if (before.length > calls.now.length) {
    refused = new Set([...refused].filter((id) => calls.now.some((c) => c.id === id)));
    calls.history = null;
    if (why && !before.some((c) => c.state === RINGING && !calls.now.some((n) => n.id === c.id))) over(why);
  }
}

function over(why) {
  if (why === "call_ended") say(t(why));
  else complain(why);
  if (NOBODY.includes(why) && !phone.tone) play(phone.cfg.tones.line, "busy", phone.device.volume);
}

export function dial(value) {
  const number = digits(value);
  return number ? start(number, "dial", number) : false;
}
// Whoever has a request calls back who asked for help, without seeing a hidden number. A job script only knows its own case
export const callBack = (id) => start(`r${id}`, "back", id);
export const callCase = (service, id) => start(`${service}${id}`, "case", service, id);
// Whether the caller of a request can be called: it is an own one, or it was until a moment ago
export const reachable = (r) => phone.cfg.requests.back && !r.own && (r.holder || !!r.until) && (!!r.number || phone.cfg.requests.hidden);

async function start(trying, what, ...args) {
  if (calls.trying) return false;
  calls.trying = trying;
  const { why } = await ask("call", what, ...args, phone.settings?.hide === true);
  calls.trying = null;
  calls.history = null;
  if (why) over(why);
  else calls.big = true;
  return !why;
}

export async function act(what, ...args) {
  const { why } = await ask("call", what, ...args);
  if (why) complain(why);
  return !why;
}

export function hang(call) {
  if (call.state === RINGING) refused.add(call.id);
  return act("hang", call.id);
}

let going = false;
export async function loadHistory() {
  if (going) return;
  going = true;
  loadPeople();
  const { value, why } = await ask("call", "list");
  going = false;
  if (why) return complain(why);
  calls.history = (Array.isArray(value) ? value : []).map(([id, number, state, seconds, name, picture]) => ({ id, number: number || null, state, seconds, name: name || null, picture: picture || null }));
  if (phone.badges.calls) {
    phone.badges = { ...phone.badges, calls: 0 };
    send("badge", { id: "calls", count: 0 });
  }
}

export async function forgetCall(id = null) {
  const { why } = await ask("call", "forget", id);
  if (why) return complain(why);
  calls.history = id ? (calls.history?.filter((c) => c.id !== id) ?? null) : [];
}
