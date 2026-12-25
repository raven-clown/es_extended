import { app } from "./store.svelte.js";
import { fetchNui } from "./nui.js";
import { PERIODS, SCOPE, SORTS } from "./stats.js";

// History, rankings and the page of one person. What came once stays until something newer is there
class Book {
  part = $state("");
  period = $state(0);
  mode = $state(0);
  arena = $state(0);
  sort = $state("");
  least = $state(false);
  users = $state(SCOPE.all);
  weapon = $state(null);
  scope = $state(SCOPE.all);
  text = $state("");
  code = $state(null);
  lens = $state("overview");
  // Who the page is about, with what was known when it was clicked. 0 is the own page
  who = $state.raw({ number: 0 });
  // The own number, the own gangs, and whether pages of others can be opened
  me = $state(0);
  mine = $state.raw([]);
  others = $state(true);
  // Numbers of other scripts: [name, label]
  extra = $state.raw([]);
  names = $state.raw({});
  waits = $state({});
  failed = $state({});
  gangs = $state.raw(null);
  players = $state.raw(null);
  weapons = $state.raw(null);
  weaponOf = $state.raw(null);
  history = $state.raw(null);
  match = $state.raw(null);
  person = $state.raw(null);
  // The match that is open stays open when the list comes again
  kept = false;
}

export const book = new Book();

const SLOW = 10000;
const waiting = new Map();
let count = 0;
let out = null;
let timer = 0;

// The server answers one question after the other. The newest one of each kind is enough
function next() {
  if (out || waiting.size === 0) return;
  const [kind, args] = waiting.entries().next().value;
  waiting.delete(kind);
  count += 1;
  out = { kind, number: count, args };
  timer = setTimeout(() => over(null), SLOW);
  fetchNui("find", { kind, number: count, args });
}

function over(data) {
  const { kind, args } = out;
  clearTimeout(timer);
  out = null;
  if (!waiting.has(kind)) {
    book.waits[kind] = false;
    book.failed[kind] = !data;
    if (data) TAKE[kind](data, args);
  }
  next();
}

function ask(kind, ...args) {
  waiting.delete(kind);
  waiting.set(kind, args);
  book.waits[kind] = true;
  book.failed[kind] = false;
  next();
}

export function found({ kind, number, data }) {
  if (out?.number !== number || out.kind !== kind) return;
  if (data?.names) book.names = { ...book.names, ...data.names };
  over(data || null);
}

const filter = () => [book.period, book.mode, book.arena, SORTS.includes(book.sort) ? SORTS.indexOf(book.sort) + 1 : book.sort];

function askUsers() {
  if (book.weapon !== null) ask("weapon", filter(), book.weapon, book.users);
}

const TAKE = {
  gangs: (data) => (book.gangs = data),
  players: (data, [asked]) => (book.players = { ...data, sort: SORTS[asked[3] - 1] ?? asked[3] }),
  weapons(data) {
    book.weapons = data;
    if (!data.rows.some(([code]) => code === book.weapon)) book.weapon = data.rows[0]?.[0] ?? null;
    if (book.weapon === null) book.weaponOf = null;
    askUsers();
  },
  weapon: (data) => (book.weaponOf = data),
  history(data) {
    if (data.next && book.history) {
      const known = new Set(book.history.rows.map((row) => row.code));
      book.history = { ...book.history, more: data.more, rows: [...book.history.rows, ...data.rows.filter((row) => !known.has(row.code))] };
      return;
    }
    book.history = data;
    if (!book.kept && !data.rows.some((row) => row.code === book.code)) {
      book.code = null;
      book.match = null;
      if (data.rows.length > 0) show(data.rows[0].code);
    }
    book.kept = false;
  },
  match: (data) => (book.match = data),
  person: (data) => (book.person = data),
};

// The window opens. Nothing that was asked before is still on its way
export function opened({ me, gangs, others, more }) {
  clearTimeout(timer);
  waiting.clear();
  out = null;
  book.waits = {};
  Object.assign(book, { me: me ?? 0, mine: gangs ?? [], others: others !== false, extra: more ?? [] });
  if (book.mine.length === 0) {
    if (book.scope === SCOPE.gang) book.scope = SCOPE.all;
    book.users = SCOPE.all;
  }
  if (!SORTS.includes(book.sort) && !book.extra.some(([name]) => name === book.sort)) book.sort = app.config.memory.sort;
  if (book.period) return;
  book.period = PERIODS.indexOf(app.config.memory.period) + 1;
  book.part = ["gangs", "players", "weapons"].find((name) => app.config.features.ranking?.[name]) ?? "";
}

export function rank(part = book.part) {
  book.part = part;
  ask(part, filter());
}

export function choose(change) {
  Object.assign(book, change);
  rank();
}

export function pickWeapon(code) {
  book.weapon = code;
  askUsers();
}

export function pickUsers(scope) {
  book.users = scope;
  askUsers();
}

export function past(change = {}) {
  Object.assign(book, change);
  ask("history", book.scope, book.text.trim() || null);
}

export function further() {
  const last = book.history?.rows.at(-1);
  if (!last || !book.history.more || book.waits.history) return;
  ask("history", book.scope, book.text.trim() || null, [last.ended, last.id]);
}

export function show(code) {
  book.code = code;
  ask("match", code);
}

// A match somebody came to from another page, also when it is not in the list
export function keep(code) {
  book.kept = true;
  show(code);
}

export function person(who = { number: 0 }) {
  const number = who.number || book.me;
  if (book.person?.number !== number) {
    book.person = null;
    book.lens = "overview";
  }
  book.who = who;
  ask("person", number === book.me ? 0 : number);
}

export function amend(a, b, reason) {
  fetchNui("amend", { code: book.code, a, b, reason });
}

export function amended({ code, ok }) {
  if (!ok) return;
  if (code === book.code) ask("match", code);
  book.kept = true;
  past();
}

export const nameOf = (code) => (typeof code === "number" ? (code > 0 ? app.config.weapons[code - 1]?.label : app.config.fists) : book.names[code]) ?? "";
export const arenaOf = (arena) => (typeof arena === "number" ? app.config.arenas[arena - 1]?.name : arena) ?? "";
