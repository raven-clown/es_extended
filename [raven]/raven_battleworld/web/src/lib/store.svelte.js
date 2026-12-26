import * as rules from "./match.js";
import { pair } from "./shade.js";
import { fetchNui } from "./nui.js";

const { PHASE } = rules;

// config is what the client sent once. The rest is only there while the player is in a match
export const app = $state({ config: null, look: "theme" });
export const here = $state({ match: null, table: false, feed: [], ring: null, prompts: [], lying: null, saving: null, hand: null, ask: null, line: null, step: -1, closed: false });
export const time = $state({ now: 0 });

const FAST = 100;
const HAND = 4500;
let ticker = 0;
let lines = 0;
let turned = 0;
const waits = {};

const later = (name, ms, run) => {
  clearTimeout(waits[name]);
  waits[name] = setTimeout(run, ms);
};

function tick() {
  time.now = performance.now();
  if (here.match) rules.fade(here.match, time.now);
}

// The clocks only run while something counts
function clocks() {
  const on = Boolean(here.match || here.ask);
  if (on && !ticker) ticker = setInterval(tick, FAST);
  else if (!on && ticker) {
    clearInterval(ticker);
    ticker = 0;
  }
}

function leave() {
  for (const name of Object.keys(waits)) if (name !== "ask") clearTimeout(waits[name]);
  Object.assign(here, { match: null, table: false, feed: [], ring: null, prompts: [], lying: null, saving: null, hand: null, line: null, step: -1, closed: false });
}

export const shades = (match) => {
  const [own, other] = rules.facing(match);
  const [a, b] = pair(match.sides[own - 1].color, match.sides[other - 1].color, app.config.colors);
  return { [own]: a, [other]: b };
};

export const flow = () => (here.match?.final ? rules.steps(here.match.final, app.config.features, app.config.finale) : []);

// Which big screen is up, "" for none
export function screen() {
  const match = here.match;
  if (!match) return "";
  const features = app.config.features;
  if (match.phase === PHASE.intro) return features.round && !match.paused ? "round" : "";
  if (match.phase === PHASE.result) return features.result && !match.walkover ? "result" : "";
  if (match.phase === PHASE.final && match.final && !here.closed) return flow()[here.step]?.[0] ?? "";
  return "";
}

function show(step) {
  const next = flow()[step];
  here.step = step;
  if (next?.[1] > 0) later("step", next[1] * 1000, () => show(step + 1));
  else clearTimeout(waits.step);
}

export function skip() {
  if (!here.match?.final || here.closed) return;
  if (screen() === "summary") {
    here.closed = true;
    return;
  }
  show(here.step + 1);
}

const TAKE = {
  enter(value, now) {
    leave();
    here.match = rules.fresh(value, now);
  },
  leave,
  phase(value, now) {
    if (!here.match) return;
    const before = here.match.phase;
    rules.setPhase(here.match, value, now);
    if (before !== value.phase) {
      here.ring = null;
      if (value.phase === PHASE.base || value.phase === PHASE.intro) here.feed = [];
    }
  },
  people: (rows) => here.match && rules.setPeople(here.match, rows),
  live: (rows) => here.match && rules.setLive(here.match, rows),
  stats: (rows) => here.match && rules.setStats(here.match, rows),
  buff: (value, now) => here.match && rules.setBuff(here.match, value, now),
  ready: (value) => here.match && (here.match.ready = value),
  face(value) {
    const person = here.match?.people[value.place];
    if (person) person.face = value.url;
  },
  upright(value) {
    const person = here.match?.people[value.place];
    if (person) Object.assign(person, { out: false, health: person.health || 50 });
  },
  kill(value) {
    const row = here.match && rules.kill(here.match, value);
    const { rows, seconds } = app.config.feed;
    if (!row || !app.config.features.feed) return;
    lines += 1;
    const id = lines;
    here.feed = [...here.feed, { ...row, id }].slice(-rows);
    setTimeout(() => (here.feed = here.feed.filter((line) => line.id !== id)), seconds * 1000);
  },
  table: (value) => (here.table = value),
  ring(value, now) {
    here.ring = value ? { from: now, till: now + value.wait * 1000, wait: value.wait, far: null, turn: turned } : null;
  },
  back(value) {
    if (!here.ring) return;
    // The short way round
    turned += ((((value.turn - turned) % 360) + 540) % 360) - 180;
    here.ring.far = value.far;
    here.ring.turn = turned;
  },
  prompts: (value) => (here.prompts = value ?? []),
  lying: (value) => (here.lying = value || null),
  saving: (value, now) => (here.saving = value ? { ...value, from: now } : null),
  hand(value) {
    here.hand = { ...value, key: (here.hand?.key ?? 0) + 1 };
    later("hand", HAND, () => (here.hand = null));
  },
  ask: (value, now) => (here.ask = value ? { ...value, till: now + value.seconds * 1000 } : null),
  final(value) {
    if (!here.match) return;
    here.match.final = value;
    here.closed = false;
    here.line = null;
    show(0);
  },
  line: (value) => (here.line = value),
  skip,
  look: (value) => (app.look = value),
};

export function take({ action, value }) {
  const now = performance.now();
  if (!TAKE[action]) return false;
  time.now = now;
  TAKE[action](value, now);
  clocks();
  return true;
}

export function setLook(name) {
  app.look = name;
  fetchNui("look", { name });
}
