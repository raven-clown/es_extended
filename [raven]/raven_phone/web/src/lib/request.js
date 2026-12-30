// Requests to a service without the page: how the game packs them, and in which order they stand
import { EVENT } from "./talk.js";

export const WAITING = 1;
export const TAKEN = 2;
export const CLOSED = 3;
// What the game says about a request, the same numbers as in server/requests.lua
export const PUSH = { row: 1, fresh: 2, message: 3, taken: 4, closed: 5 };

const or = (v) => (v === false || v === undefined ? null : v);

export const readRequest = ([id, service, state, taker, takerName, name, number, picture, x, y, last, what, body, from, unread, holder, own, ends]) => ({
  id, service, state, taker: taker || 0, takerName: or(takerName), name: or(name), number: or(number), picture: or(picture), x: or(x), y: or(y), last, what: or(what), body: body || "", from: from || 0, unread: unread || 0, holder: holder === true, own: own === true,
  ends: Array.isArray(ends) && ends.length ? ends : null,
});

// who is 0 for the caller and -1 for nobody. Who writes for the service comes with a name
export const readLine = (timeOf) => ([id, who, kind, body, name, picture]) => ({ id, key: id, at: timeOf(id), sender: who, kind, body, ref: null, by: or(name), face: or(picture) });

// The own ones first, then the ones that wait, then the ones somebody else has. The newest of each on top
const rank = (r) => (r.holder ? 0 : r.state === WAITING ? 1 : 2);
export const inOrder = (list) => [...list].sort((a, b) => rank(a) - rank(b) || b.id - a.id);

// What the number on the icon counts: nobody took it, or somebody answered in an own one
export const waits = (r) => (r.own ? 0 : r.state === WAITING ? 1 : r.unread);
export const counted = (list) => list.reduce((n, r) => n + waits(r), 0);

export const put = (list, row) => (list.some((r) => r.id === row.id) ? list.map((r) => (r.id === row.id ? row : r)) : [...list, row]);

// One change of the game. Returns the new list
export function change(list, code, args) {
  if (code === PUSH.row || code === PUSH.fresh) return put(list, readRequest(args[0]));
  const [id] = args;
  if (code === PUSH.closed) return list.filter((r) => r.id !== id);
  return list.map((r) => {
    if (r.id !== id) return r;
    if (code === PUSH.taken) return { ...r, state: TAKEN, taker: args[1], takerName: or(args[2]), holder: false, unread: 0 };
    const [, last, what, body, from] = args;
    return { ...r, last, what, body, from, unread: args[8] || 0 };
  });
}

// The ones that are over, as long as their caller can still be called: until is the moment that ends
export const readDone = (now) => ([row, seconds]) => ({ ...readRequest(row), until: now + seconds * 1000 });
export const doneAfter = (list, r, seconds, now) => (r && seconds ? [{ ...r, state: CLOSED, holder: false, until: now + seconds * 1000 }, ...list.filter((d) => d.id !== r.id)] : list);

// How the request of a caller stands after something happened in the chat. state is null without an open one
export function stateAfter(state, name, kind, body) {
  if (kind !== EVENT) return { state: state || WAITING, name };
  const [what, ...rest] = String(body).split(" ");
  if (what === "desktaken") return { state: TAKEN, name: rest.join(" ") || null };
  if (what === "deskclosed") return { state: null, name: null };
  if (what === "deskback" || what === "deskcalled" || what === "desknobody") return { state: what === "deskback" ? WAITING : state || WAITING, name: what === "deskback" ? null : name };
  return { state, name };
}
