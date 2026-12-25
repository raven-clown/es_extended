// What the window knows, and everything it works out from it. The server sends each member once and then only what changed, so the time of
// whoever is on duty goes on here

const BITS = { see: 1, hours: 2, invite: 4, rank: 8, kick: 16, money: 32, log: 64, pay: 128 };
const LATEST = 5;
// The filter of the history a kind belongs to, all others are about people
const PARTS = { on: "duty", off: "duty", extra: "pay", rules: "pay", paid: "pay" };

export const EMPTY = { setup: null, me: null, phone: false, days: [], sums: null, all: false, count: null, money: null, latest: null, rows: new Map(), listed: false, week: 0, stale: false };

export const list = (value) => (Array.isArray(value) ? value : []);

export const within = (from, to, start, stop) => Math.max(0, Math.min(to, stop) - Math.max(from, start));

export const may = (board, right) => Boolean(board.me && board.me.bits & BITS[right]);

const readMe = ([n, grade, bits, id]) => ({ n, grade, bits, id });

// A part of a shift that ended is no longer counted by the row, so it goes into the days and the week
function count(board, before, after, now) {
  if (!before?.from || after?.from === before.from) return board;
  const till = after?.last > 0 ? after.last : now;
  if (!board.sums || !(board.all || before.n === board.me?.n)) return board;
  return { ...board, sums: board.sums.map((sum, i) => sum + within(before.from, till, board.days[i], board.days[i + 1])) };
}

function put(rows, before, row, week) {
  const next = { ...before, ...row };
  if (before?.from && row.from !== before.from && row.last > 0 && typeof before.week === "number" && row.week === undefined) next.week = before.week + within(before.from, row.last, week, Infinity);
  rows.set(row.n, next);
}

export function opened(old, page) {
  const setup = page.setup ?? old.setup;
  const same = old.setup !== null && (!page.setup || page.setup.mark === old.setup.mark);
  const rows = new Map(same ? [...old.rows].map(([n, row]) => [n, { ...row, id: 0, since: 0, from: 0 }]) : []);
  for (const row of list(page.crew)) rows.set(row.n, { ...rows.get(row.n), ...row });
  return {
    setup, rows, phone: page.phone === true, me: readMe(page.me), days: list(page.hours?.days), sums: page.hours?.sums ? list(page.hours.sums) : null, all: page.hours?.all === true,
    count: page.count ?? null, money: page.money ?? null, latest: page.latest ? list(page.latest) : null, listed: same && old.listed, week: old.week, stale: true,
  };
}

export function changed(old, news, now) {
  let board = { ...old, rows: new Map(old.rows) };
  if (news.me) board.me = readMe(news.me);
  if (typeof news.count === "number") board.count = news.count;
  for (const row of list(news.rows)) {
    const before = board.rows.get(row.n);
    board = count(board, before, row, now);
    if (!before) board.stale = true;
    put(board.rows, before, row, board.week);
  }
  for (const n of list(news.gone)) {
    board = count(board, board.rows.get(n), null, now);
    board.rows.delete(n);
  }
  if (news.lines && board.latest) board.latest = ahead(board.latest, news.lines).slice(0, LATEST);
  return board;
}

export function listed(old, page) {
  let board = { ...old, listed: true, stale: false, week: page.week ?? old.week };
  const rows = new Map();
  for (const row of list(page.rows)) {
    board = count(board, old.rows.get(row.n), row, page.now);
    rows.set(row.n, { ...row, phone: row.phone ?? old.rows.get(row.n)?.phone });
  }
  board.rows = rows;
  return board;
}

// New lines come the oldest first, the history has the newest first
export function ahead(rows, lines, filter = "all") {
  const known = new Set(rows.map((row) => row.id));
  const fresh = list(lines).filter((line) => !known.has(line.id) && (filter === "all" || filter === (PARTS[line.kind] ?? "people")));
  return fresh.length ? [...fresh.reverse(), ...rows] : rows;
}

export const mine = (board) => board.rows.get(board.me?.n) ?? null;

// Whoever came first is on top
export const crew = (board) => [...board.rows.values()].filter((row) => row.since > 0).sort((a, b) => a.since - b.since || a.n - b.n);

export function days(board, now) {
  if (!board.sums) return null;
  const running = [...board.rows.values()].filter((row) => row.from > 0 && (board.all || row.n === board.me?.n));
  return board.sums.map((sum, i) => ({ from: board.days[i], to: board.days[i + 1], seconds: running.reduce((all, row) => all + within(row.from, now, board.days[i], board.days[i + 1]), sum) }));
}

export const week = (board, row, now) => (typeof row.week === "number" ? row.week + (row.from > 0 ? within(row.from, now, board.week, Infinity) : 0) : null);

const plain = (text) => String(text ?? "").toLocaleLowerCase();
const digits = (text) => String(text ?? "").replace(/\D/g, "");

export function members(board, { search = "", sort = "rank" }, now) {
  const words = plain(search).split(/\s+/).filter(Boolean);
  const number = digits(search);
  const fits = (row) => words.every((word) => plain(row.name).includes(word)) || (board.phone && number.length > 1 && /^[\d\s()+-]+$/.test(search.trim()) && digits(row.phone).includes(number));
  const name = (a, b) => a.name.localeCompare(b.name) || a.n - b.n;
  const last = (row) => (row.since > 0 ? Infinity : (row.last ?? 0));
  const ways = {
    rank: (a, b) => b.grade - a.grade || name(a, b),
    name,
    hours: (a, b) => (week(board, b, now) ?? -1) - (week(board, a, now) ?? -1) || name(a, b),
    last: (a, b) => (last(a) === last(b) ? 0 : last(b) - last(a)) || name(a, b),
  };
  return [...board.rows.values()].filter(fits).sort(ways[sort] ?? ways.rank);
}

export const rankName = (board, grade) => list(board.setup?.grades).find((entry) => entry.grade === grade)?.label ?? String(grade);

// Every rank from the highest down, and what choosing it would do to a member
export function ranks(board, row) {
  const all = [...list(board.setup?.grades)].sort((a, b) => a.grade - b.grade);
  const at = all.findIndex((entry) => entry.grade === row.grade);
  return all.map((entry, i) => ({ ...entry, steps: i - at, now: entry.grade === row.grade, over: entry.grade - board.me.grade })).reverse();
}

export const below = (board, row) => row.n !== board.me?.n && row.grade < (board.me?.grade ?? 0);
