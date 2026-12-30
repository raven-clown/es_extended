import { ask, send as tell } from "./nui.js";
import { can, complain, notify, phone, t } from "./phone.svelte.js";
import { money } from "./bank.svelte.js";
import { faceOf, loadPeople, nameOf } from "./people.svelte.js";
import { ACCOUNT, BILL, DATE, DUE, ENVELOPE, EVENT, GONE, PAID, GROUP, MUTED, PAIR, PICTURE, PLACE, CARD, DESK, SERVICE, merge, readBody, timeOf } from "./talk.js";
import { WAITING, stateAfter } from "./request.js";

const NAME_MS = 1500;
const TYPING_MS = 5000;

// open is the number of the room on the screen
export const chats = $state({ list: null, failed: false, rooms: {}, open: null, typing: {}, drafts: {} });
let turn = 0;
// What arrives for a chat while it is read for the first time: { [id]: messages }
const coming = new Map();
// The calendar hears about appointments in chats
let planned = () => {};
export const onPlanned = (run) => (planned = run);

export function forgetChats() {
  turn += 1;
  coming.clear();
  Object.assign(chats, { list: null, failed: false, rooms: {}, open: null, typing: {}, drafts: {} });
}

const badge = (count) => {
  phone.badges = { ...phone.badges, messages: count };
  tell("badge", { id: "messages", count });
};

const readRow = ([id, kind, name, picture, last, sender, what, body, unread, flags, role, uid, number, nick, quiet]) => ({
  id, kind, name: name || null, picture: picture || null, last, sender: sender || 0, what: what === false ? null : what, body: body || "", unread, flags, admin: role === 1, uid: uid || null, number: number || null, nick: nick || null, quiet: quiet || 0,
});
const readMessage = ([id, sender, kind, body, ref]) => ({ id, key: id, at: timeOf(id), sender, kind, body, ref: ref || null });
const readMember = ([uid, number, name, picture, role, read, reached, nick]) => ({ uid, number, name: name || null, picture: picture || null, admin: role === 1, read, reached, nick: nick || null });

export const seeing = (id) => phone.shown && !phone.locked && phone.app === "messages" && chats.open === id;
export const rowOf = (id) => chats.list?.find((r) => r.id === id);
// A muted chat may be loud again after a while
export const isMuted = (r) => (r.flags & MUTED) > 0 && !(r.quiet && r.quiet * 1000 <= Date.now());
export const roomName = (r) => (r.kind === PAIR ? r.nick || nameOf(r.number, r.name) : r.kind === DESK ? t(`service_${r.name}`) : r.name || "");
export const roomFace = (r) => (r.kind === PAIR ? faceOf(r.number, r.picture) : r.picture);
export const others = (room) => room.members.filter((m) => m.uid !== phone.me.uid);

export function whoIs(room, uid) {
  if (uid === phone.me.uid) return { uid, me: true, name: t("me"), nick: room.members.find((m) => m.uid === uid)?.nick, number: phone.me.number, picture: phone.me.picture };
  const one = room.members.find((m) => m.uid === uid) || room.people[uid];
  return one ? { uid, number: one.number, nick: one.nick, name: one.nick || nameOf(one.number, one.name), picture: faceOf(one.number, one.picture) } : { uid, name: roomName(room) || t("call_unknown"), picture: null };
}

export function dayName(at) {
  const d = new Date(at);
  const gone = Math.round((new Date(phone.now).setHours(0, 0, 0, 0) - new Date(at).setHours(0, 0, 0, 0)) / 86400000);
  if (gone < 1) return t("today");
  if (gone === 1) return t("yesterday");
  return d.toLocaleDateString(t("date_locale"), { weekday: gone < 7 ? "long" : undefined, day: "numeric", month: "long" });
}

// One line about a message, for the list and for notifications
export function brief(kind, body) {
  const v = readBody(kind, body);
  if (kind === GONE) return t("chat_unsent");
  if (kind === PICTURE) return v.text || t("chat_picture");
  if (kind === PLACE) return t("chat_place");
  if (kind === CARD) return t("chat_card", v.name);
  if (kind === DATE) return t("chat_date", v.title);
  if (kind === ACCOUNT) return t("chat_account");
  if (kind === ENVELOPE) return t("envelope");
  if (kind === DUE) return [t("due_line", money(v.amount)), v.label].filter(Boolean).join("  ");
  if (kind === BILL) return [t("chat_bill_line", money(v.amount)), v.note].filter(Boolean).join("  ");
  if (kind === PAID) return [t("chat_paid_line", money(v.amount)), v.note].filter(Boolean).join("  ");
  if (kind === EVENT && v.what === "desktaken" && v.name) return t("event_desktaken_by", v.name);
  if (kind === EVENT) return ["name", "add", "kick", "plan", "unplan"].includes(v.what) ? t(`event_${v.what}`, v.name) : v.what === "leave" ? t("event_leave", v.name) : t(`event_${v.what}`);
  return v.text;
}

export async function loadChats() {
  const mine = turn;
  chats.failed = false;
  loadPeople();
  const { value, why } = await ask("chat", "rooms");
  if (mine !== turn) return;
  if (why) {
    chats.failed = !chats.list;
    return complain(why);
  }
  chats.list = Array.isArray(value) ? value.map(readRow) : [];
}

function takeIn(room, value) {
  const list = (v) => (Array.isArray(v) ? v : []);
  room.messages = merge(room.messages, list(value.messages).map(readMessage));
  for (const m of list(value.refs)) room.refs[m[0]] = readMessage(m);
  for (const [uid, number, name, picture] of list(value.people)) room.people[uid] = { uid, number, name: name || null, picture: picture || null };
  for (const [id, uid, kind] of list(value.reactions)) room.reactions[id] = { ...room.reactions[id], [uid]: kind };
  // Who of a service wrote something, where the config shows it
  for (const [id, name] of list(value.names)) {
    const one = room.messages.find((m) => m.id === id);
    if (one) one.by = name;
  }
}
const readDesk = (raw) => (Array.isArray(raw) ? { service: raw[0] || null, state: raw[1] || null, name: raw[2] || null, writes: raw[3] === true } : null);

export async function loadRoom(id) {
  const mine = turn;
  loadPeople();
  if (!chats.rooms[id] && !coming.has(id)) coming.set(id, []);
  const { value, why } = await ask("chat", "room", id);
  if (mine !== turn) return null;
  const late = coming.get(id) || [];
  coming.delete(id);
  if (why) {
    complain(why);
    if (why === "chat_gone") drop(id);
    return null;
  }
  const head = value.room;
  const was = chats.rooms[id];
  // After a break in between the old ones would leave a gap
  const gap = was?.messages.length && value.messages.length && value.more && value.messages[value.messages.length - 1][0] > was.messages[was.messages.length - 1].id;
  const next = {
    id, kind: head.kind, name: head.name || null, picture: head.picture || null, theme: head.theme || null, flags: head.flags, quiet: head.quiet || 0, blocks: !!head.blocks, unread: head.unread, desk: readDesk(head.desk),
    members: head.members.map(readMember), messages: was && !gap ? was.messages : [], waiting: was?.waiting || [], refs: was?.refs || {}, people: was?.people || {}, reactions: {}, more: was && !gap ? was.more : value.more, busy: was?.busy || false,
    pins: (Array.isArray(value.pins) ? value.pins : []).map(readMessage).sort((a, b) => a.id - b.id),
  };
  if (was && !gap) next.reactions = was.reactions;
  // The same room goes on: a message on its way or older ones being read still belong to it
  if (was) Object.assign(was, next);
  else chats.rooms[id] = next;
  const room = chats.rooms[id];
  takeIn(room, value);
  if (late.length) room.messages = merge(room.messages, late);
  return room;
}

export async function loadOlder(id) {
  const room = chats.rooms[id];
  if (!room || room.busy || !room.more || !room.messages.length) return false;
  room.busy = true;
  const first = room.messages[0].id;
  const { value, why } = await ask("chat", "room", id, first);
  room.busy = false;
  if (why) return complain(why), false;
  if (room.messages[0]?.id !== first) return false;
  room.more = value.more;
  takeIn(room, value);
  return true;
}

function toList(id, values) {
  if (!chats.list) return;
  const row = rowOf(id);
  if (row) Object.assign(row, values);
  else chats.list = [...chats.list, { id, kind: PAIR, name: null, picture: null, unread: 0, flags: 0, admin: false, uid: null, number: null, ...values }];
}

function drop(id) {
  if (chats.list) chats.list = chats.list.filter((r) => r.id !== id);
  delete chats.rooms[id];
  if (chats.open === id) chats.open = null;
}

export async function markRead(id) {
  const row = rowOf(id);
  const room = chats.rooms[id];
  if (row) row.unread = 0;
  if (room) room.unread = 0;
  phone.notices = phone.notices.filter((n) => n.tag !== `chat${id}`);
  const { value, why } = await ask("chat", "read", id);
  if (!why) badge(value);
}

let count = 0;
// room is one of chats.rooms, or { number } for somebody new. Returns the number of the room
export async function sendTo(room, kind, body, ref = null, again = null) {
  const wait = again || { key: `w${++count}`, id: 0, at: Date.now(), sender: phone.me.uid, kind, body, ref };
  if (again) {
    const one = room.waiting.find((m) => m.key === again.key);
    if (one) one.failed = false;
  } else room.waiting.push(wait);
  const { value, why } = await ask("chat", "send", room.id || room.number, kind, kind === PICTURE ? body.slice(0, 12) + readBody(kind, body).text : body, ref);
  if (why) {
    const one = room.waiting.find((m) => m.key === wait.key);
    if (one) one.failed = true;
    complain(why);
    return null;
  }
  const [id, message, clean, arrived] = value;
  room.waiting = room.waiting.filter((m) => m.key !== wait.key);
  const done = { id: message, key: wait.key, at: timeOf(message), sender: phone.me.uid, kind, body: clean, ref };
  if (room.id) {
    room.messages = merge(room.messages, [done]);
    if (room.desk) room.desk.state ||= WAITING;
    if (arrived) for (const m of room.members) if (m.uid !== phone.me.uid && room.kind === PAIR) m.reached = message;
  }
  toList(id, { last: message, sender: phone.me.uid, what: kind, body: clean, unread: 0, ...(room.id || rowOf(id) ? {} : { kind: room.kind || PAIR, number: room.kind === DESK ? null : room.number, name: room.name, picture: room.picture, uid: room.uid }) });
  return id;
}

// A message the server wrote for this player: money cards are not made by the page
export function written(id, message, kind, body) {
  const room = chats.rooms[id];
  const sender = phone.me.uid;
  if (room) room.messages = merge(room.messages, [{ id: message, key: message, at: timeOf(message), sender, kind, body, ref: null }]);
  toList(id, { last: message, sender, what: kind, body, unread: 0 });
}

// Where the player is, sent to a service without opening its chat
export async function placeTo(number) {
  const at = await tell("spot");
  if (at?.x === undefined) return complain("failed"), false;
  const { value, why } = await ask("chat", "send", number, PLACE, `${at.x} ${at.y}`, null);
  if (why) return complain(why), false;
  const [id, message, clean] = value;
  if (chats.list && !rowOf(id)) loadChats();
  written(id, message, PLACE, clean);
  if (chats.rooms[id]?.desk) chats.rooms[id].desk.state ||= WAITING;
  return true;
}

async function announce(id, [, sender, kind, body], [what, name, picture, number, shown, face, nick]) {
  await Promise.race([loadPeople(), new Promise((done) => setTimeout(done, NAME_MS))]);
  if (seeing(id)) return;
  const who = nick || nameOf(number || "", shown);
  const text = brief(kind, body);
  const title = what === PAIR ? who : roomName({ kind: what, name });
  notify({
    app: "messages", tag: `chat${id}`, page: "chat", data: { id }, title, text: what === GROUP ? `${who}: ${text}` : text,
    face: what === SERVICE ? null : { name: title, picture: what === PAIR ? faceOf(number, face) : picture || null },
  });
}

const live = {
  message([id, raw, head, unread, flags], has) {
    const m = readMessage(raw);
    if (head[0] === DESK && head[4]) m.by = head[4];
    if (m.kind === DATE || (m.kind === EVENT && /^(un)?plan /.test(m.body))) planned();
    const room = chats.rooms[id];
    if (room) {
      room.messages = merge(room.messages, [m]);
      if (room.desk) Object.assign(room.desk, stateAfter(room.desk.state, room.desk.name, m.kind, m.body));
      const from = room.members.find((v) => v.uid === m.sender);
      if (from) from.read = from.reached = Math.max(from.read, m.id);
      if (m.ref && !room.refs[m.ref] && !room.messages.some((v) => v.id === m.ref)) loadRoom(id);
    } else coming.get(id)?.push(m);
    if (chats.typing[id]?.uid === m.sender) delete chats.typing[id];
    const [kind, name, picture, number, shown, face, nick] = head;
    const seen = seeing(id);
    const row = rowOf(id);
    const counts = m.kind !== EVENT;
    toList(id, {
      kind, last: m.id, sender: m.sender, what: m.kind, body: m.body, flags, unread: seen ? 0 : (row?.unread || 0) + (counts ? 1 : 0),
      ...(kind === PAIR ? { number, name: shown || null, picture: face || null, nick: nick || null, uid: m.sender } : { name: name || null, picture: picture || null }),
    });
    phone.badges = { ...phone.badges, messages: unread };
    if (seen) return markRead(id);
    if (room && counts) room.unread += 1;
    // Help is on the way, or not any more
    const tells = counts || (kind === DESK && /^desk(taken|back|closed)/.test(m.body));
    if (has && tells && !(flags & MUTED)) announce(id, raw, head);
  },
  read([id, uid, last]) {
    const one = chats.rooms[id]?.members.find((m) => m.uid === uid);
    if (one) one.read = one.reached = Math.max(one.read, last);
  },
  typing([id, uid]) {
    const until = Date.now() + TYPING_MS;
    chats.typing[id] = { uid, until };
    setTimeout(() => chats.typing[id]?.until === until && delete chats.typing[id], TYPING_MS);
  },
  react([id, message, uid, kind]) {
    setReaction(id, message, uid, kind);
  },
  unsent([id, message]) {
    takeBack(id, message);
  },
  room([id]) {
    if (chats.rooms[id]) loadRoom(id);
    if (chats.list) loadChats();
  },
  gone([id, unread]) {
    if (chats.open === id) complain("chat_left");
    drop(id);
    phone.badges = { ...phone.badges, messages: unread };
  },
};
export const onLive = ({ what, args, has }) => live[what]?.(args, has);

function setReaction(id, message, uid, kind) {
  const room = chats.rooms[id];
  if (!room) return;
  const next = { ...room.reactions[message] };
  if (kind) next[uid] = kind;
  else delete next[uid];
  room.reactions[message] = next;
}

function takeBack(id, message) {
  const room = chats.rooms[id];
  const one = room?.messages.find((m) => m.id === message);
  if (one) Object.assign(one, { kind: GONE, body: "", ref: null });
  if (room) room.pins = room.pins.filter((m) => m.id !== message);
  if (room?.refs[message]) Object.assign(room.refs[message], { kind: GONE, body: "" });
  const row = rowOf(id);
  if (row?.last === message) Object.assign(row, { what: GONE, body: "" });
}

export async function react(id, message, kind) {
  const me = phone.me.uid;
  const before = chats.rooms[id].reactions[message]?.[me] || 0;
  const next = before === kind ? 0 : kind;
  setReaction(id, message, me, next);
  const { why } = await ask("chat", "react", id, message, next);
  if (why) {
    setReaction(id, message, me, before);
    complain(why);
  }
}

export async function unsend(id, message) {
  const { why } = await ask("chat", "unsend", id, message);
  if (why) return complain(why);
  takeBack(id, message);
}

export async function hideMessage(id, message) {
  const { why } = await ask("chat", "hide", id, message);
  if (why) return complain(why);
  const room = chats.rooms[id];
  if (room) room.messages = room.messages.filter((m) => m.id !== message);
}

// It comes back as a change of the room
export async function pinMessage(id, message, on) {
  const { why } = await ask("chat", "pin", id, message, on);
  if (why) complain(why, why === "pins_full" ? phone.cfg.messages.pins : "");
}

// minutes: how long a muted chat stays quiet, 0 is until they say so
export async function setFlags(id, flags, minutes = null) {
  const row = rowOf(id);
  const room = chats.rooms[id];
  const { value, why } = await ask("chat", "flags", id, flags, minutes);
  if (why) return complain(why);
  const quiet = !(flags & MUTED) ? 0 : minutes === null ? (row || room)?.quiet || 0 : minutes ? Math.floor(Date.now() / 1000) + minutes * 60 : 0;
  for (const one of [row, room]) if (one) Object.assign(one, { flags, quiet });
  badge(value);
}

// Both come back as a change of the room, like for everybody else in it
export const setNick = async (id, uid, nick) => {
  const { why } = await ask("chat", "nick", id, uid, nick);
  if (why) complain(why);
  return !why;
};

export async function setTheme(room, theme) {
  const before = room.theme;
  room.theme = theme;
  const { why } = await ask("chat", "theme", room.id, theme || "");
  if (!why) return;
  room.theme = before;
  complain(why);
}
export const themeOf = (room) => (room?.theme && can("themes") && phone.cfg.messages.themes.find((v) => v.name === room.theme)) || null;

export async function clearChat(id) {
  const { value, why } = await ask("chat", "clear", id);
  if (why) return complain(why);
  const row = rowOf(id);
  if (row?.kind === GROUP) Object.assign(row, { what: null, body: "", unread: 0 });
  if (row?.kind === GROUP && chats.rooms[id]) Object.assign(chats.rooms[id], { messages: [], more: false });
  else drop(id);
  badge(value);
}

export async function leaveChat(id) {
  const { value, why } = await ask("chat", "leave", id);
  if (why) return complain(why);
  drop(id);
  badge(value);
}

export async function block(room, number, on) {
  const { why } = await ask("chat", "block", number, on);
  if (why) return complain(why), false;
  if (room) room.blocks = on;
  return true;
}

const names = new Map();
export async function placeName(x, y) {
  const key = `${x} ${y}`;
  if (!names.has(key)) names.set(key, tell("placeName", { x, y }).then((v) => v?.name || ""));
  return names.get(key);
}
