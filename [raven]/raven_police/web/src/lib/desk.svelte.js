import { EMPTY, merge } from "./desk.js";
import { fetchNui, inGame } from "./nui.js";

export const desk = $state({ open: false, tab: "now", now: 0, selected: null, muted: {} });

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
  if (!message.full) return;
  clearInterval(timer);
  timer = setInterval(tick, 1000);
  if (!board.me.history) desk.tab = "now";
  desk.open = true;
}

export function op(name, id, result) {
  if (inGame) fetchNui("op", { name, id, result });
  else mock?.op(name, id, result);
}

export async function page(name, options = {}) {
  const answer = inGame ? await fetchNui("page", { name, options }) : await mock?.page(name, options);
  if (!answer || answer.failed) return null;
  return { rows: Array.isArray(answer.rows) ? answer.rows : [], more: answer.more === true };
}

export function mute(kind, on) {
  desk.muted[kind] = on;
  fetchNui("mute", { kind, on });
}

export function close() {
  if (!desk.open) return;
  take(false);
  fetchNui("close");
}

export const waypoint = (x, y) => fetchNui("waypoint", { x, y });
