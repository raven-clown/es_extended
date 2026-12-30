// What the window makes of the messages of the server. Rows are named by client/window.lua, moves are id, x, y, heading one after the other

export const EMPTY = { cases: new Map(), officers: new Map(), moves: new Map(), latest: [], me: { id: 0 } };

// The pages in the header, in their order. The names are the flags of the server
export const VIEWS = ["board", "charge", "prisoners", "records"];

const changed = (before, rows, gone) => {
  if (!rows?.length && !gone?.length) return before;
  const out = new Map(before);
  for (const id of gone ?? []) out.delete(id);
  for (const row of rows ?? []) out.set(row.id, row);
  return out;
};

// The arrow turns the short way, so its angle may go past a full turn
const turned = (before, heading) => (before === undefined ? -heading : before + ((((-heading - before) % 360) + 540) % 360) - 180);

function moved(before, list, gone) {
  if (!list?.length && !gone?.length) return before;
  const out = new Map(before);
  for (const id of gone ?? []) out.delete(id);
  for (let i = 0; i + 3 < (list?.length ?? 0); i += 4) out.set(list[i], { x: list[i + 1], y: list[i + 2], turn: turned(before.get(list[i])?.turn, list[i + 3]) });
  return out;
}

export function merge(before, message) {
  const board = message.full ? EMPTY : before;
  return {
    cases: changed(board.cases, message.cases, message.over),
    officers: changed(board.officers, message.officers, message.left),
    moves: moved(board.moves, message.moves, message.left),
    // An empty list of the game arrives as an object
    latest: message.latest ? [...(Array.isArray(message.latest) ? message.latest : [])] : board.latest,
    me: message.me ?? board.me,
  };
}

const gap = (a, b) => (a && b ? Math.hypot(a.x - b.x, a.y - b.y) : null);

const RANK = { mine: 0, open: 1, taken: 2 };

// state: mine, open (nobody goes there) or taken
export function cases(board, now, L) {
  const own = board.moves.get(board.me.id);
  return [...board.cases.values()]
    .map((entry) => {
      const crew = Array.isArray(entry.crew) ? entry.crew : [];
      const names = crew.map((id) => (id === board.me.id ? L.you : board.officers.get(id)?.name)).filter(Boolean);
      return { ...entry, crew, names, state: crew.includes(board.me.id) ? "mine" : crew.length ? "taken" : "open", waited: Math.max(0, now - entry.at), left: Math.max(0, entry.till - now), meters: gap(own, entry) };
    })
    .sort((a, b) => RANK[a.state] - RANK[b.state] || a.n - b.n);
}

// The buttons of a case for this officer
export function actions(entry, board, full) {
  if (entry.state === "mine") return entry.crew[0] === board.me.id ? ["finish", "leave"] : ["leave"];
  const busy = [...board.cases.values()].some((other) => Array.isArray(other.crew) && other.crew.includes(board.me.id));
  if (!board.me.take || busy || entry.crew.length >= full) return [];
  return [entry.crew.length ? "join" : "take"];
}

// Whether this officer can call back who asked for help. call is the service of the phone
export const callable = (entry) => entry.state === "mine" && !!entry.call;

// The name of a kind, a number when it is still in the config
export const kind = (row, kinds) => row.title ?? (typeof row.kind === "number" ? kinds[row.kind - 1] : row.kind) ?? "";
