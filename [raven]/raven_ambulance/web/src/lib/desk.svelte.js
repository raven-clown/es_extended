import { EMPTY, merge } from "./desk.js";
import { fetchNui, inGame } from "./nui.js";

const TABS = ["dispatch", "history", "stats", "blacklist"];

export const desk = $state({ open: false, tab: "", now: 0, sort: "long", selected: null, target: null });

let board = $state.raw(EMPTY);
let ahead = 0;
let mock = null;

export const read = {
  get board() {
    return board;
  },
};

export const useMock = (answers) => (mock = answers);

const tick = () => (desk.now = Math.floor(Date.now() / 1000 + ahead));

let timer = 0;

export const tabs = (setup) => TABS.filter((name) => setup?.[name]);

export function take(message, setup) {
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
  const known = tabs(setup);
  if (!known.includes(desk.tab)) desk.tab = known[0] ?? "";
  desk.open = true;
}

export function op(name, a, b) {
  if (inGame) fetchNui("op", { name, a, b });
  else mock?.op(name, a, b);
}

export async function page(name, options = {}) {
  const answer = inGame ? await fetchNui("page", { name, options }) : await mock?.page(name, options);
  return Array.isArray(answer?.rows) ? answer : null;
}

export function close() {
  if (!desk.open) return;
  take(false);
  fetchNui("close");
}

export const waypoint = (x, y) => fetchNui("waypoint", { x, y });

// The game closes the window, the phone comes out in its place
export const callBack = (entry) => fetchNui("callBack", { id: entry.call });
