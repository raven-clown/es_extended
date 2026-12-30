import { ask, send } from "./nui.js";
import { brief } from "./chats.svelte.js";
import { complain, notify, phone, say, t } from "./phone.svelte.js";
import { faceOf, loadPeople, nameOf } from "./people.svelte.js";
import { CLOSED, PUSH, WAITING, change, counted, doneAfter, inOrder, put, readDone, readLine, readRequest } from "./request.js";
import { GROUP, PICTURE, merge, readBody, timeOf } from "./talk.js";
import { ALL, listOf } from "./work.js";

// The requests of the services the player is on duty for. places are their numbers, open is the request on the screen,
// talks are the messages of what was opened: { [id]: { id, kind, members, people, messages, waiting, refs, reactions, more, busy } }
// done are the finished ones whose caller can still be called
export const desk = $state({ places: [], list: [], done: [], open: null, talks: {}, gone: null, trying: false });
let turn = 0;
export const finished = () => desk.done.filter((r) => r.until > phone.now);

const sorted = $derived(inOrder(desk.list));
const waiting = $derived(counted(desk.list));
export const requests = () => sorted;
export const deskCount = () => waiting;
export const onDuty = () => desk.places.length > 0;
export const requestOf = (id) => desk.list.find((r) => r.id === id) || (desk.gone?.id === id ? desk.gone : null);
export const serviceName = (index) => t(`service_${phone.cfg.services[index - 1]?.name}`);
export const callerName = (r) => (r.name || r.number ? nameOf(r.number, r.name) : t("call_hidden"));
export const callerLetters = (r) => (r.name || r.number ? callerName(r) : "");
export const callerFace = (r) => (r.number ? faceOf(r.number, r.picture) : null);
export const stateText = (r) => (r.state === CLOSED ? t("event_deskclosed") : r.state === WAITING ? t("desk_waits") : r.taker === phone.me.uid ? t("desk_mine") : r.takerName ? t("event_desktaken_by", r.takerName) : t("event_desktaken"));
export const seeingDesk = (id) => phone.shown && !phone.locked && phone.app === "messages" && desk.open === id;

export function forgetDesk() {
  turn += 1;
  Object.assign(desk, { places: [], list: [], done: [], open: null, talks: {}, gone: null, trying: false });
}

export function onDesks({ places, rows, done }) {
  desk.places = listOf(places);
  desk.list = listOf(rows).map(readRequest);
  desk.done = listOf(done).map(readDone(Date.now()));
  if (desk.open && !desk.list.some((r) => r.id === desk.open)) {
    if (!desk.places.length) complain("desk_off");
    desk.open = null;
  }
  for (const id of Object.keys(desk.talks)) if (Number(id) !== desk.open) delete desk.talks[id];
  if (desk.open) loadTalk(desk.open);
}

const readMessage = readLine(timeOf);
const blank = (id) => ({ id, kind: GROUP, members: [], people: {}, messages: [], waiting: [], refs: {}, reactions: {}, more: false, busy: false, ready: false });

// Who wrote is a person of the room, so a message looks like one in a group
function person(talk, r, m) {
  if (m.sender === 0) talk.people[0] = { uid: 0, number: r.number, name: callerName(r), picture: r.picture };
  else if (m.sender > 0 && (m.by || !talk.people[m.sender])) talk.people[m.sender] = { uid: m.sender, number: null, name: m.by || t("desk_colleague"), picture: m.face || talk.people[m.sender]?.picture || null };
}

function takeIn(talk, r, messages) {
  for (const m of messages) person(talk, r, m);
  talk.messages = merge(talk.messages, messages);
}

export async function loadTalk(id, before = null) {
  const mine = turn;
  loadPeople();
  desk.talks[id] ||= blank(id);
  const talk = desk.talks[id];
  if (before && talk.busy) return false;
  talk.busy = before !== null;
  const { value, why } = await ask("desk", "open", id, before);
  if (mine !== turn || desk.talks[id] !== talk) return false;
  talk.busy = false;
  if (why) {
    if (why === "desk_gone" && !desk.gone) desk.open = desk.open === id ? null : desk.open;
    complain(why);
    return false;
  }
  const [raw, messages, more] = value;
  const r = readRequest(raw);
  desk.list = put(desk.list, r);
  const list = listOf(messages).map(readMessage);
  // After a break in between the old ones would leave a gap
  const newest = talk.messages.at(-1);
  if (!before && newest && more && list.at(-1)?.id > newest.id) talk.messages = [];
  if (before || !talk.ready || !talk.messages.length) talk.more = more;
  talk.ready = true;
  takeIn(talk, r, list);
  return true;
}
export const loadBefore = (id) => {
  const first = desk.talks[id]?.messages[0]?.id;
  return first && desk.talks[id].more ? loadTalk(id, first) : false;
};

const known = (id) => desk.list.find((r) => r.id === id);

export function openRequest(id) {
  if (id && !known(id)) return complain("desk_gone");
  if (desk.gone && desk.gone.id !== id) delete desk.talks[desk.gone.id];
  desk.gone = null;
  desk.open = id;
  if (id) loadTalk(id);
}

function announce(r, text, bits) {
  notify({ app: "messages", tag: `desk${r.id}`, page: "desk", data: { request: r.id }, work: bits, title: `${serviceName(r.service)}: ${callerName(r)}`, text, face: { name: callerLetters(r), picture: callerFace(r) } });
}

export function onDesk({ code, args }) {
  const id = code === PUSH.row || code === PUSH.fresh ? args[0][0] : args[0];
  const before = known(id);
  if (code === PUSH.closed) desk.done = doneAfter(finished(), before, args[1], Date.now());
  if (code === PUSH.closed && before && desk.open === id) desk.gone = { ...before, state: CLOSED, holder: false, until: desk.done.find((r) => r.id === id)?.until };
  desk.list = change(desk.list, code, args);
  const r = known(id);
  const talk = desk.talks[id];
  if (code === PUSH.closed) {
    phone.notices = phone.notices.filter((n) => n.tag !== `desk${id}`);
    if (talk && desk.open !== id) delete desk.talks[id];
    return;
  }
  if (!r) return;
  const seen = seeingDesk(id);
  if (code === PUSH.message) {
    const [, message, kind, body, from, bits, cut, name] = args;
    if (talk?.ready) {
      // A long text only comes in full when somebody looks
      if (!cut) takeIn(talk, r, [{ id: message, key: message, at: timeOf(message), sender: from || 0, kind, body, ref: null, by: name || null, face: null }]);
      else if (desk.open === id) loadTalk(id);
      else talk.ready = false;
    }
    if (seen) {
      if (r.unread) read(id);
    } else if (bits !== ALL) loadPeople().then(() => announce(r, brief(kind, body), bits));
    return;
  }
  // What happened to it is a line in its chat
  if (talk?.ready && desk.open === id) loadTalk(id);
  else if (talk) talk.ready = false;
  if (code === PUSH.fresh && args[1] !== ALL && !seen) loadPeople().then(() => announce(r, r.what === null ? t("desk_new") : brief(r.what, r.body), args[1]));
}

export function read(id) {
  const r = known(id);
  if (r?.unread) {
    desk.list = put(desk.list, { ...r, unread: 0 });
    ask("desk", "read", id);
  }
  phone.notices = phone.notices.filter((n) => n.tag !== `desk${id}`);
}

async function act(what, ...args) {
  if (desk.trying) return false;
  desk.trying = true;
  const { value, why } = await ask("desk", what, ...args);
  desk.trying = false;
  if (why) complain(why);
  return why ? false : value;
}

export async function take(id) {
  const value = await act("take", id);
  if (!value) return;
  const r = readRequest(value);
  desk.list = put(desk.list, r);
  if (r.x !== null) showWay(r);
}
export function showWay({ x, y }) {
  send("waypoint", { x, y });
  say(t("chat_marked"));
}
export const giveBack = (id) => act("give", id);
export const close = (id, how = null) => act("close", id, how);

let count = 0;
export async function write(id, kind, body, again = null) {
  const talk = desk.talks[id];
  const wait = again || { key: `d${++count}`, id: 0, at: Date.now(), sender: phone.me.uid, kind, body, ref: null };
  if (again) {
    const one = talk.waiting.find((m) => m.key === again.key);
    if (one) one.failed = false;
  } else talk.waiting.push(wait);
  const mine = turn;
  const { value, why } = await ask("desk", "say", id, kind, kind === PICTURE ? body.slice(0, 12) + readBody(kind, body).text : body);
  if (mine !== turn) return;
  if (why) {
    const one = talk.waiting.find((m) => m.key === wait.key);
    if (one) one.failed = true;
    complain(why);
    return;
  }
  const [message, clean] = value;
  talk.waiting = talk.waiting.filter((m) => m.key !== wait.key);
  talk.messages = merge(talk.messages, [{ id: message, key: wait.key, at: timeOf(message), sender: phone.me.uid, kind, body: clean, ref: null }]);
}
