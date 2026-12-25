import { EMPTY, changed, listed, may, opened } from "./board.js";
import { fetchNui, inGame } from "./nui.js";

const TABS = ["overview", "members", "pay", "history"];

// open counts up with every opening, so a page knows that what it shows is old
export const win = $state({ open: false, turn: 0, tab: "overview", now: 0, picked: null });

let board = $state.raw(EMPTY);
// The last lines that happened while the window was open
let lines = $state.raw([]);
let ahead = 0;
let timer = 0;
let mock = null;

export const read = {
  get board() {
    return board;
  },
  get lines() {
    return lines;
  },
};

export const useMock = (answer) => (mock = answer);

const tick = () => (win.now = Math.floor(Date.now() / 1000 + ahead));

export const tabs = (config) => TABS.filter((name) => (name !== "history" || (config.history && may(board, "log"))) && (name !== "pay" || (config.pay && board.setup?.pay)));

export function open({ board: page, page: tab }, config) {
  ahead = page.now - Date.now() / 1000;
  board = opened(board, page);
  lines = [];
  tick();
  clearInterval(timer);
  timer = setInterval(tick, 5000);
  const known = tabs(config);
  win.tab = known.includes(tab) ? tab : "overview";
  if (!board.rows.has(win.picked)) win.picked = null;
  win.turn += 1;
  win.open = true;
}

export function news(value, config) {
  if (!win.open) return;
  tick();
  board = changed(board, value, win.now);
  if (value.lines) lines = value.lines;
  if (win.picked !== null && !board.rows.has(win.picked)) win.picked = null;
  if (!tabs(config).includes(win.tab)) win.tab = "overview";
}

export function shut() {
  win.open = false;
  clearInterval(timer);
}

export function close() {
  if (!win.open) return;
  shut();
  fetchNui("close");
}

// null when it did not work. The reason was already shown by the game
export async function ask(name, options = {}) {
  const answer = inGame ? await fetchNui("ask", { name, options }) : await mock?.(name, options);
  return !answer || answer.failed ? null : answer;
}

export async function loadMembers() {
  const turn = win.turn;
  const answer = await ask("members");
  if (turn !== win.turn) return true;
  if (answer) {
    board = listed(board, answer);
    tick();
  }
  return Boolean(answer);
}
