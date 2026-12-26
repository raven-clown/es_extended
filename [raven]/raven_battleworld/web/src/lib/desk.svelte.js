import * as books from "./books.svelte.js";
import { app } from "./store.svelte.js";
import { fetchNui } from "./nui.js";
import { over, soon } from "./plans.js";
import { MODE, capped, draftOf, duelOf, keepOf, termsOf } from "./rooms.js";

// The window. rooms is { [code]: room }, view is the page in front
export const desk = $state({
  open: false, council: false, deaf: false, gangsHere: true, me: { gangs: [], leads: [], citizen: false, inside: null }, rooms: {}, view: "rooms", from: "ranking", seen: null, crew: {}, gangs: null, stories: {}, sets: [], log: null, draft: null, busy: false, now: 0,
  // later is whether the create page plans a match, when is its day, minute and note
  plans: null, plansFailed: false, later: false, when: null,
  // Challenges of the gangs somebody leads. challenge is whether the create page makes one
  duels: [], challenge: false,
});

const KEPT = "raven_battleworld_room";
let ticker = 0;
let silence = 0;

export const ask = (name, ...values) => fetchNui("do", [app.config.actions[name], ...values]);

function clock() {
  desk.now = performance.now();
}

const stamp = (room, now) => ({ ...room, till: now + (room.left ?? 0) });

function kept() {
  try {
    return JSON.parse(localStorage.getItem(KEPT));
  } catch {
    return null;
  }
}

export function look(code) {
  desk.seen = code;
  if (code) ask("look", code);
}

const COUNCIL = ["create", "limits"];

export function plans() {
  desk.plansFailed = false;
  clearTimeout(silence);
  silence = setTimeout(() => (desk.plansFailed = true), 6000);
  ask("plans");
}

// The clock of the server
export function clockNow() {
  const past = Math.floor((desk.now - desk.plans.at) / 60000);
  return { today: desk.plans.today, minute: desk.plans.minute + past };
}

export function to(view, later) {
  if (view === "create" && later !== undefined) {
    desk.later = later;
    desk.challenge = false;
    const { today, minute } = later ? clockNow() : {};
    if (later && (!desk.when || over(desk.when, today, minute))) desk.when = { ...soon(today, minute), note: desk.when?.note ?? "" };
  }
  if (view === "schedule") plans();
  if (view === "create" && !desk.draft) desk.draft = draftOf(app.config, kept(), desk.gangsHere);
  if (view === "create" && !desk.gangs && desk.gangsHere) ask("gangs");
  if (view === "limits" && desk.council) ask("lock");
  if (view === "ranking") books.rank();
  if (view === "history") {
    if (books.book.code) books.keep(books.book.code);
    books.past();
  }
  if (view === "person") books.person(books.book.who);
  if (view === "ranking" || view === "history") desk.from = view;
  desk.view = view;
}

export function toChallenge() {
  to("create", false);
  desk.challenge = true;
  Object.assign(desk.draft, { mode: MODE.gangs, ...app.config.points.modes[0], ...duelOf(desk.draft, desk.me, desk.gangs), limits: capped(desk.draft.limits, app.config.weapons) });
}

export function toPerson(who) {
  books.book.who = who;
  to("person");
}

export function toMatch(code) {
  books.book.code = code;
  to("history");
}

export function join(code, side, password) {
  if (desk.busy) return;
  desk.busy = true;
  setTimeout(() => (desk.busy = false), 1500);
  ask("join", code, side ?? 0, password || undefined);
}

export function create() {
  if (desk.busy) return;
  desk.busy = true;
  setTimeout(() => (desk.busy = false), 2500);
  try {
    localStorage.setItem(KEPT, JSON.stringify(keepOf(desk.draft)));
  } catch {
    // Only this one time then
  }
  fetchNui("create", { ...termsOf($state.snapshot(desk.draft)), ...(desk.later ? $state.snapshot(desk.when) : {}), ...(desk.challenge ? { challenge: true } : {}) });
}

export function close() {
  if (!desk.open) return;
  TAKE.shut();
  fetchNui("shut");
}

const TAKE = {
  window(value, now) {
    desk.council = value.council;
    desk.deaf = value.deaf === true;
    if (desk.gangsHere !== (value.gang !== false)) desk.draft = null;
    desk.gangsHere = value.gang !== false;
    desk.me = { gangs: value.gangs ?? [], leads: value.leads ?? [], citizen: value.citizen, inside: value.inside ?? null };
    desk.rooms = Object.fromEntries((value.rooms ?? []).map((room) => [room.code, stamp(room, now)]));
    desk.duels = (value.challenges ?? []).map((one) => stamp(one, now));
    desk.gangs = null;
    desk.busy = false;
    books.opened(value);
    const makes = desk.challenge ? desk.me.leads.length > 0 : desk.council;
    if (value.view === "challenge") {
      if (desk.me.leads.length > 0) toChallenge();
      else desk.view = "rooms";
    } else if (value.view) {
      if (value.view === "person") books.book.who = { number: 0 };
      to(value.view);
    } else if (desk.me.inside) {
      desk.seen = desk.me.inside;
      desk.view = "lobby";
    } else if (desk.view === "lobby" || (!makes && COUNCIL.includes(desk.view))) desk.view = "rooms";
    else if (desk.view !== "rooms") to(desk.view);
    desk.open = true;
    clearInterval(ticker);
    ticker = setInterval(clock, 200);
  },
  shut() {
    desk.open = false;
    clearInterval(ticker);
  },
  rooms(value, now) {
    const rooms = { ...desk.rooms };
    for (const room of value.rows ?? []) rooms[room.code] = stamp(room, now);
    for (const code of value.gone ?? []) {
      delete rooms[code];
      if (desk.me.inside === code) desk.me.inside = null;
      if (desk.seen === code && desk.view === "lobby") desk.view = "rooms";
    }
    desk.rooms = rooms;
  },
  challenges: (value, now) => (desk.duels = value.map((one) => stamp(one, now))),
  challenged(ok) {
    desk.busy = false;
    if (ok && desk.view === "create") desk.view = "rooms";
  },
  plans(value, now) {
    clearTimeout(silence);
    desk.plansFailed = false;
    desk.plans = { ...value, at: now };
  },
  planned(ok) {
    desk.busy = false;
    if (!ok) return;
    desk.when = null;
    if (desk.view === "create") desk.view = "schedule";
  },
  deaf: (value) => (desk.deaf = value),
  crew: (value) => (desk.crew = { ...desk.crew, [value.code]: { people: value.people, meetings: value.meetings } }),
  gangs(value) {
    desk.gangs = value;
    // Numbers of people change while the page is kept
    for (const side of ["a", "b"]) if (desk.draft?.[side]) desk.draft[side] = value.find((gang) => gang.id === desk.draft[side].id) ?? null;
    if (desk.challenge && desk.draft) Object.assign(desk.draft, duelOf(desk.draft, desk.me, value));
  },
  story: (value) => (desk.stories = { ...desk.stories, [`${value.a}:${value.b}`]: value.story }),
  locks(value) {
    desk.sets = value.sets;
    desk.log = value.log;
  },
  found: books.found,
  amended: books.amended,
  joined(code) {
    desk.busy = false;
    if (!code) return;
    desk.me.inside = code;
    if (!desk.open) return;
    look(code);
    desk.view = "lobby";
  },
  created(code) {
    desk.busy = false;
    if (!code) return;
    look(code);
    desk.view = "lobby";
  },
};

export function leaveRoom() {
  ask("leave");
  desk.me.inside = null;
  desk.view = "rooms";
}

export function take({ action, value }) {
  if (!TAKE[action]) return false;
  const now = performance.now();
  desk.now = now;
  TAKE[action](value, now);
  return true;
}
