import { clock, distance, fill } from "./format.js";

// What the window makes of the messages of the server. Rows are named by client/dispatch.lua, moves are id, x, y, heading one after the other

export const EMPTY = { cases: new Map(), medics: new Map(), moves: new Map(), info: { auto: false, today: 0, average: false }, me: { id: 0, leads: false, may: false } };

const changed = (before, rows, gone, key) => {
  if (!rows?.length && !gone?.length) return before;
  const out = new Map(before);
  for (const id of gone ?? []) out.delete(id);
  for (const row of rows ?? []) out.set(row[key], row);
  return out;
};

// The arrow turns the short way, so its angle may go past a full turn
const turned = (before, heading) => (before === undefined ? -heading : before + ((((-heading - before) % 360) + 540) % 360) - 180);

function moved(before, list) {
  if (!list?.length) return before;
  const out = new Map(before);
  for (let i = 0; i + 3 < list.length; i += 4) out.set(list[i], { x: list[i + 1], y: list[i + 2], turn: turned(before.get(list[i])?.turn, list[i + 3]) });
  return out;
}

export function merge(before, message) {
  const board = message.full ? EMPTY : before;
  const { info, me } = message;
  return {
    cases: changed(board.cases, message.cases, message.over, "n"),
    medics: changed(board.medics, message.medics, message.left, "id"),
    moves: moved(board.moves, message.moves),
    info: info ? { auto: info[0], today: info[1], average: info[2] } : board.info,
    me: me ? { id: me[0], leads: me[1] === true, may: me[2] === true } : board.me,
  };
}

const gap = (a, b) => (a && b ? Math.hypot(a.x - b.x, a.y - b.y) : null);

const RANK = { mine: 0, asked: 0, open: 1, taken: 2 };

// state: mine, asked (this medic is asked), open, taken. held is true while somebody else is asked for it
export function cases(board, sort, now) {
  const { me } = board;
  const own = board.moves.get(me.id);
  return [...board.cases.values()]
    .map((entry) => {
      const crew = entry.medics ?? [];
      const state = crew.includes(me.id) ? "mine" : entry.asked === me.id ? "asked" : crew.length < entry.want ? "open" : "taken";
      const waited = Math.max(0, now - entry.called);
      const left = entry.till ? Math.max(0, entry.till - now) : null;
      return {
        ...entry, crew, state, waited, left, meters: gap(own, entry), held: entry.asked !== undefined && entry.asked !== me.id, part: left === null ? 0 : Math.min(1, waited / Math.max(1, entry.till - entry.called)),
        names: crew.map((id) => board.medics.get(id)?.name).filter(Boolean),
      };
    })
    .sort((a, b) => RANK[a.state] - RANK[b.state] || (sort === "near" && a.meters !== null ? a.meters - b.meters : a.called - b.called) || a.n - b.n);
}

export const waiting = (list) => list.filter((entry) => entry.state !== "taken" && !entry.crew.length).length;

export function groups(board) {
  const own = board.moves.get(board.me.id);
  const all = [...board.medics.values()].map((medic) => {
    const goes = medic.case === undefined ? undefined : board.cases.get(medic.case);
    return { ...medic, me: medic.id === board.me.id, goes, meters: goes ? gap(board.moves.get(medic.id), goes) : medic.id === board.me.id ? null : gap(own, board.moves.get(medic.id)) };
  });
  const byName = (a, b) => a.name.localeCompare(b.name) || a.id - b.id;
  return {
    queue: all.filter((medic) => medic.state === "queue" || medic.state === "asked").sort((a, b) => (a.place ?? 0) - (b.place ?? 0) || a.id - b.id),
    busy: all.filter((medic) => medic.state === "busy").sort(byName),
    out: all.filter((medic) => medic.state === "out").sort(byName),
  };
}

// The buttons of a case for this medic
export function actions(entry, board, setup) {
  const mine = board.medics.get(board.me.id);
  const rule = setup.dispatch || {};
  if (entry.state === "mine") return rule.more && entry.crew.length < setup.most ? ["more", "release"] : ["release"];
  if (entry.state === "asked") return ["take", "pass"];
  const byTurn = board.info.auto && rule.queue && !setup.list;
  if (entry.state === "open" && mine && mine.state !== "busy" && !entry.held && !byTurn) return ["take"];
  return [];
}

// Whether this medic can call back who asked for help. call is the number of the case on the phone
export const callable = (entry) => entry.state === "mine" && !!entry.call;

// Who a leader can send there
export function free(entry, board, setup) {
  if (!board.me.leads || !entry || entry.crew.length >= setup.most) return [];
  const list = groups(board);
  return [...list.queue, ...list.out].filter((medic) => !medic.me);
}

export function span(seconds, L) {
  const minutes = Math.floor(Math.max(0, seconds) / 60);
  if (minutes < 60) return fill(L.minutes, { n: minutes });
  const hours = Math.floor(minutes / 60);
  return minutes % 60 ? `${fill(L.hours, { n: hours })} ${fill(L.minutes, { n: minutes % 60 })}` : fill(L.hours, { n: hours });
}

export const far = (meters, L) => (meters === null || meters === undefined ? "" : distance(meters, L).join(""));

export function when(at, now, L) {
  const then = new Date(at * 1000);
  const today = new Date(now * 1000);
  const time = `${String(then.getHours()).padStart(2, "0")}:${String(then.getMinutes()).padStart(2, "0")}`;
  const day = (date) => Math.round(new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime() / 86400000);
  const gone = day(today) - day(then);
  if (gone <= 0) return `${L.today} ${time}`;
  if (gone === 1) return `${L.yesterday} ${time}`;
  return `${then.getDate()} ${String(L.months).split(" ")[then.getMonth()] ?? then.getMonth() + 1} ${time}`;
}

const HELPED = new Set(["medic", "group", "heal", "saline"]);

// How an old case ended: its bill when a medic helped, the reason when not
export function ending(row, L) {
  if (!HELPED.has(row.how)) return { text: L[`end_${row.how}`] ?? row.how, look: "off" };
  if (row.open) return { text: L.unpaid, look: "open" };
  if (row.paid > 0) return { text: L.paid, look: "good" };
  return { text: row.fee > 0 ? L.cancelled : L.free, look: "off" };
}

export const SORTS = {
  cases: (a, b) => b.cases - a.cases,
  arrive: (a, b) => (a.arrive ?? Infinity) - (b.arrive ?? Infinity),
  duty: (a, b) => b.duty - a.duty,
  fees: (a, b) => b.fees - a.fees,
};

export const ranked = (rows, sort) => [...rows].sort((a, b) => (SORTS[sort](a, b) || 0) || b.cases - a.cases || a.name.localeCompare(b.name));

export const time = (seconds) => (seconds === undefined || seconds === null ? "" : clock(seconds));

// What stands on the card while a medic is asked, goes somewhere or waits for their turn. Only one of them at a time
export const card = (offer, job, queue) => (offer ? "offer" : job ? "job" : queue ? "queue" : null);
