import { listOf } from "./charge.js";
import { EMPTY, VIEWS, merge } from "./desk.js";
import { fetchNui, inGame } from "./nui.js";

// near = { ids } who stands close, null until it is known. jail goes up with every change of the prisoners
export const desk = $state({ open: false, view: "board", tab: "now", now: 0, selected: null, near: null, jail: 0, muted: {}, stars: {} });

let board = $state.raw(EMPTY);
let ahead = 0;
let mock = null;
let timer = 0;

export const read = {
  get board() {
    return board;
  },
};

export const useMock = (answers) => (mock = answers);

const tick = () => (desk.now = Math.floor(Date.now() / 1000 + ahead));

export function take(message) {
  if (!message) {
    desk.open = false;
    clearInterval(timer);
    return;
  }
  ahead = message.now - Date.now() / 1000;
  board = merge(board, message);
  tick();
  if (message.jail) desk.jail += 1;
  if (!board.me.history) desk.tab = "now";
  if (!board.me[desk.view]) desk.view = VIEWS.find((name) => board.me[name]) ?? desk.view;
  if (!message.full) return;
  clearInterval(timer);
  timer = setInterval(tick, 1000);
  desk.open = true;
}

export function op(name, id, result) {
  if (inGame) fetchNui("op", { name, id, result });
  else mock?.op(name, id, result);
}

// null when it was refused or never came
export async function page(name, options = {}) {
  const answer = inGame ? await fetchNui("page", { name, options }) : await mock?.page(name, options);
  if (!answer || answer.failed) return null;
  return { ...answer, rows: listOf(answer.rows), more: answer.more === true };
}

export function watch(on) {
  if (!on) desk.near = null;
  if (inGame) fetchNui("near", { on });
  else mock?.near(on);
}

export async function mute(kind, on) {
  desk.muted[kind] = on;
  const answer = await fetchNui("mute", { kind, on });
  if (answer?.kept === false) desk.muted[kind] = !on;
}

// Every kind that is off, also when it was the phone that turned it off
export function muted(kinds) {
  const off = new Set(Array.isArray(kinds) ? kinds : []);
  for (const kind of new Set([...Object.keys(desk.muted).map(Number), ...off])) desk.muted[kind] = off.has(kind);
}

export function star(charge, on) {
  desk.stars[charge] = on;
  fetchNui("star", { charge, on });
}

export function close() {
  if (!desk.open) return;
  take(false);
  fetchNui("close");
}

export const waypoint = (x, y) => fetchNui("waypoint", { x, y });

// The game closes the window, the phone comes out in its place
export const callBack = (entry) => fetchNui("callBack", { service: entry.call, id: entry.id });
