// Messages and calls without the page: times, texts and what belongs together
export const GONE = 0;
export const TEXT = 1;
export const PICTURE = 2;
export const PLACE = 3;
export const CARD = 4;
export const EVENT = 5;
export const DATE = 6;
export const ACCOUNT = 7;
export const BILL = 8;
export const PAID = 9;
export const ENVELOPE = 10;
export const DUE = 11;
export const PAIR = 1;
export const GROUP = 2;
export const SERVICE = 3;
// The own chat with a service such as the police
export const DESK = 4;
export const MUTED = 1;
export const PINNED = 2;

const START = 1767225600000;
const TOGETHER_MS = 300000;

// The number of a message carries when it was written
export const timeOf = (id) => Math.floor(id / 256) + START;

export function readBody(kind, body) {
  const text = String(body ?? "");
  if (kind === PLACE) {
    const [x, y] = text.split(" ").map(Number);
    return { x, y };
  }
  if (kind === CARD) {
    const at = text.indexOf(" ");
    return { number: text.slice(0, at), name: text.slice(at + 1) };
  }
  if (kind === DATE) {
    const [id, at, ...rest] = text.split(" ");
    return { id: Number(id), at: Number(at) || 0, title: rest.join(" ") };
  }
  if (kind === ACCOUNT) return { number: text };
  if (kind === ENVELOPE) return { id: Number(text) };
  if (kind === DUE) {
    const [id, amount, ...rest] = text.split(" ");
    return { id: Number(id), amount: Number(amount) || 0, label: rest.join(" ") };
  }
  if (kind === BILL) {
    const [id, amount, count, ...rest] = text.split(" ");
    return { id: Number(id), amount: Number(amount) || 0, count: Number(count) || 1, note: rest.join(" ") };
  }
  if (kind === PAID) {
    const [ref, uid, amount, ...rest] = text.split(" ");
    return { ref, uid: Number(uid), amount: Number(amount) || 0, note: rest.join(" ") };
  }
  if (kind === PICTURE) {
    const [name, width, height, ...rest] = text.split(" ");
    return { name, width: Number(width) || 1, height: Number(height) || 1, text: rest.join(" ") };
  }
  if (kind === EVENT) {
    const [what, ...rest] = text.split(" ");
    const [name, extra] = rest.join(" ").split("\t");
    return extra === undefined ? { what, name } : { what, name, extra };
  }
  return { text };
}

const or = (v) => (v === false || v === undefined ? null : v);
// An envelope the way the server packs it. mine is what I got out of it, amount is unknown as long as it is a secret
export const readEnvelope = ([message, state, left, shares, amount, own, mine, till, wish, design, random]) => ({ message, state, left, shares, amount: or(amount), own, mine: or(mine), till, wish: wish || "", design: design || null, random });
// Nobody is told when its time is over
export const stateOf = (one, now) => ((one.state === "open" || one.state === "waiting") && one.till * 1000 <= now ? "over" : one.state);

const day = (at) => new Date(at).toDateString();

// Days between messages, and which ones of the same person stand together
export function lines(messages) {
  const out = [];
  messages.forEach((m, i) => {
    const before = messages[i - 1];
    const after = messages[i + 1];
    const near = (a, b) => a && b && a.sender === b.sender && (a.by || null) === (b.by || null) && a.kind !== EVENT && b.kind !== EVENT && Math.abs(b.at - a.at) < TOGETHER_MS && day(a.at) === day(b.at);
    if (!before || day(before.at) !== day(m.at)) out.push({ key: `d${m.key}`, day: m.at });
    out.push({ key: m.key, m, first: !near(before, m), last: !near(m, after) });
  });
  return out;
}

// Two lists of messages as one, each once and in order
export function merge(a, b) {
  const all = new Map();
  for (const m of [...a, ...b]) all.set(m.id, { ...all.get(m.id), ...m });
  return [...all.values()].sort((x, y) => x.id - y.id);
}

// 0 sent, 1 arrived, 2 read. In a group it is read when everybody has
export function reached(id, others) {
  if (!others.length) return 0;
  if (others.every((m) => m.read >= id)) return 2;
  return others.some((m) => m.reached >= id || m.read >= id) ? 1 : 0;
}

export function countReactions(byUid, me) {
  const out = new Map();
  for (const [uid, kind] of Object.entries(byUid || {})) {
    const one = out.get(kind) || { kind, count: 0, mine: false };
    one.count += 1;
    one.mine ||= Number(uid) === me;
    out.set(kind, one);
  }
  return [...out.values()].sort((a, b) => b.count - a.count || a.kind - b.kind);
}

// The size a picture has in a message
export function frame(width, height, wide = 250, high = 320) {
  const k = Math.min(wide / width, high / height);
  return { width: Math.round(Math.max(120, width * k)), height: Math.round(Math.max(90, height * k)) };
}

export const pinnedFirst = (list) => [...list].sort((a, b) => (b.flags & PINNED) - (a.flags & PINNED) || b.last - a.last);
