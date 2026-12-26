// The match as the page knows it. Everything here only changes the object it gets, `now` is in ms

export const PHASE = { base: 1, intro: 2, fight: 3, result: 4, field: 5, final: 6, over: 7 };
export const HOW = { out: 1, time: 2, health: 3, draw: 4, left: 5, gave: 6, council: 7 };

const EMPTY = { kills: 0, deaths: 0, assists: 0, revives: 0, damage: 0, arms: [] };

export function setPhase(match, row, now) {
  const before = match.phase;
  if (row.phase === PHASE.result) match.took = row.took ?? 0;
  Object.assign(match, { phase: row.phase, round: row.round, a: row.a, b: row.b, deciding: row.deciding, last: row.last, how: row.how, winner: row.winner, walkover: row.walkover });
  match.paused = row.paused !== 0;
  match.rest = row.left;
  match.till = now + row.left;
  match.resumes = row.paused === 2 ? now + row.resume : 0;
  if (before === row.phase) return;
  match.ready = null;
  if (row.phase !== PHASE.fight && row.phase !== PHASE.result) {
    match.closer = 0;
    for (const person of Object.values(match.people)) Object.assign(person, { out: false, health: 100 });
  }
}

export function setPeople(match, rows) {
  for (const row of rows) {
    const known = match.people[row.place];
    const next = { id: row.id, side: row.side, name: row.name, out: Boolean(row.out), gone: Boolean(row.gone), rate: row.rate ?? null };
    if (known) Object.assign(known, next);
    else match.people[row.place] = { place: row.place, health: 100, armour: 0, face: null, buffs: {}, ...EMPTY, ...next };
  }
}

export function fresh(data, now) {
  const match = {
    code: data.code, place: data.place, side: data.side, arena: data.arena, size: data.size, need: data.need, time: data.time, locker: data.locker, weapons: data.weapons, limits: data.limits ?? [],
    sides: [data.a, data.b], people: {}, phase: 0, ready: null, closer: 0, took: 0, final: null,
  };
  setPeople(match, data.people ?? []);
  setPhase(match, data.phase, now);
  // Whoever comes back in the middle of a round
  for (const row of data.people ?? []) match.people[row.place].out = Boolean(row.out);
  return match;
}

export const left = (match, now) => Math.max(0, match.paused ? match.rest : match.till - now) / 1000;

// The own side is always the left one
export const facing = (match) => (match.side === 2 ? [2, 1] : [1, 2]);

export const scoreOf = (match, side) => (side === 1 ? match.a : match.b);

// The own person first, everybody else in the order they came
export function crew(match, side) {
  return Object.values(match.people)
    .filter((person) => person.side === side && !person.gone)
    .sort((a, b) => (b.place === match.place) - (a.place === match.place) || a.place - b.place);
}

export const alive = (people) => people.reduce((n, person) => n + (person.out ? 0 : 1), 0);

export function setLive(match, rows) {
  for (const [place, health, armour] of rows) {
    const person = match.people[place];
    if (!person) continue;
    if (person.health !== health) person.health = health;
    if (person.armour !== armour) person.armour = armour;
  }
}

export function setStats(match, rows) {
  for (const row of rows) {
    const person = match.people[row.place];
    if (person) Object.assign(person, { kills: row.kills, deaths: row.deaths, assists: row.assists, revives: row.revives, damage: row.damage, arms: row.arms ?? [] });
  }
}

// What a line of the list says, or null when nobody is known
export function kill(match, row) {
  const victim = match.people[row.victim];
  if (!victim) return null;
  victim.out = true;
  victim.health = 0;
  victim.buffs = {};
  const killer = match.people[row.killer] ?? null;
  match.closer = row.killer;
  return {
    killer: killer && { name: killer.name, own: killer.side === match.side }, victim: { name: victim.name, own: victim.side === match.side }, weapon: row.weapon, ring: row.ring, head: row.head,
    me: match.place > 0 && (row.killer === match.place || row.victim === match.place),
  };
}

export function setBuff(match, row, now) {
  const person = match.people[row.place];
  if (!person) return;
  const buffs = { ...person.buffs };
  if (row.seconds > 0) buffs[row.buff] = { from: now, till: now + row.seconds * 1000 };
  else delete buffs[row.buff];
  person.buffs = buffs;
}

// Drops what ran out, so nothing has to look every frame
export function fade(match, now) {
  for (const person of Object.values(match.people)) {
    const over = Object.entries(person.buffs).filter(([, buff]) => buff.till <= now);
    if (over.length === 0) continue;
    const buffs = { ...person.buffs };
    for (const [name] of over) delete buffs[name];
    person.buffs = buffs;
  }
}

// How big the rows of the table are: the first set with room for everybody
export const sized = (sets, people) => sets.find(([most]) => people <= most) ?? sets.at(-1);

export function ranked(people) {
  return [...people].sort((a, b) => b.kills - a.kills || b.damage - a.damage || a.deaths - b.deaths || a.place - b.place);
}

// Which big screens follow the last round, and how long. The summary stays
export function steps(final, features, finale) {
  const out = [];
  if (!final.walkover) {
    if (features.winner && finale.winner > 0) out.push(["winner", finale.winner]);
    if (features.victory && finale.victory > 0) out.push(["victory", finale.victory]);
    if (features.play && final.play > 0) out.push(["play", final.play]);
  }
  if (features.summary) out.push(["summary", 0]);
  return out;
}

// Who stands in line, best one first
export function line(final, most) {
  const worth = (row) => (row.mvp ? 1000 : 0) + (row.award ? 1 : 0);
  return final.people
    .filter((row) => !row.gone && (final.winner === 0 || row.side === final.winner))
    .map((row, i) => [row, i])
    .sort(([a, i], [b, j]) => worth(b) - worth(a) || i - j)
    .slice(0, most)
    .map(([row]) => row);
}

// Where each of them stands from left to right, as a part of the screen. The best one is in the middle
export function spots(count) {
  const gap = Math.min(0.17, 0.8 / Math.max(1, count));
  return Array.from({ length: count }, (_, i) => 0.5 + (i % 2 ? -1 : 1) * Math.ceil(i / 2) * gap);
}
