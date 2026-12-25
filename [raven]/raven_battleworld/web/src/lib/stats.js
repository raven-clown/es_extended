// Numbers of the history, the rankings and the page of one person, as they are shown

import { fill } from "./text.js";

export const PERIODS = ["day", "month", "season", "ever"];
export const SORTS = ["points", "kda", "kills", "rate", "revives", "mvps"];
export const SCOPE = { all: 1, gang: 2, own: 3 };

// Whoever is in no gang has a shield without letters
export const nobody = (L) => ({ name: L.no_gang, bare: true, color: "#6d778b" });

export const kdaOf = (row) => ((row.kills + row.assists) / Math.max(1, row.deaths)).toFixed(2);
export const part = (value, all) => (all > 0 ? Math.round((value / all) * 100) : 0);
export const per = (value, rounds) => (value / Math.max(1, rounds)).toFixed(2);

const two = (n) => String(n).padStart(2, "0");
const dayOf = (date) => new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();

// Today, yesterday, or 23 Dec. The year only when it is another one
export function day(seconds, L, now = new Date()) {
  const date = new Date(seconds * 1000);
  const days = Math.round((dayOf(now) - dayOf(date)) / 86400000);
  if (days === 0) return L.today;
  if (days === 1) return L.yesterday;
  const text = `${date.getDate()} ${L.months.split(" ")[date.getMonth()]}`;
  return date.getFullYear() === now.getFullYear() ? text : `${text} ${date.getFullYear()}`;
}

export function when(seconds, L, now = new Date()) {
  const date = new Date(seconds * 1000);
  return `${day(seconds, L, now)} ${two(date.getHours())}:${two(date.getMinutes())}`;
}

// How a match ended for a side, 0 is a draw
export const wonBy = (match, side) => (match.winner === 0 ? 0 : match.winner === side ? 1 : 2);

// Everybody's average is the ring in the middle, so 0.5 is average and 1 twice as good or more
export const reach = (own, all) => own.map((value, i) => (all[i] > 0 ? Math.min(1, (value / all[i]) * 0.5) : value > 0 ? 1 : 0));

export const corner = (i, far) => {
  const turn = (Math.PI / 3) * i - Math.PI / 2;
  return [Math.cos(turn) * far, Math.sin(turn) * far];
};

// Steps of an axis from 0, five at most, with round numbers
export function axis(most) {
  if (!(most > 0)) return [0, 1];
  const rough = most / 5;
  const size = 10 ** Math.floor(Math.log10(rough));
  const step = Math.max(1, [1, 2, 5, 10].map((n) => n * size).find((n) => n >= rough) ?? size * 10);
  const out = [0];
  while (out.at(-1) < most) out.push(out.at(-1) + step);
  return out;
}

export const LINES = {
  kda: (point) => (point.kills + point.assists) / Math.max(1, point.deaths),
  kills: (point) => point.kills,
  deaths: (point) => point.deaths,
  damage: (point) => point.damage,
};

export const mean = (values) => (values.length ? values.reduce((all, value) => all + value, 0) / values.length : 0);

// Where the deeds of the best moment are on its line, 0 to 1. They keep a distance, so every name can be read
export function track(deeds, length) {
  const edge = 0.07;
  const room = 1 - edge * 2;
  const gap = Math.min(0.2, room / Math.max(1, deeds.length - 1));
  const out = deeds.map(([at]) => edge + (Math.min(at, length) / Math.max(1, length)) * room);
  for (let i = 1; i < out.length; i += 1) out[i] = Math.max(out[i], out[i - 1] + gap);
  for (let i = out.length - 1, most = 1 - edge; i >= 0; i -= 1, most -= gap) out[i] = Math.min(out[i], most);
  return { spots: out, gap };
}

// How far the line is at a time. It reaches each deed when it happens
export function along(deeds, spots, length, ms) {
  let [from, a] = [0, 0];
  for (let i = 0; i <= deeds.length; i += 1) {
    const [to, b] = i < deeds.length ? [deeds[i][0], spots[i]] : [length, 1];
    if (ms <= to) return to > from ? a + ((Math.max(from, ms) - from) / (to - from)) * (b - a) : b;
    [from, a] = [to, b];
  }
  return 1;
}

// "3 kills in 8 seconds"
export function deedText(play, L) {
  const count = (kind) => play.deeds.filter((deed) => deed[1] === kind).length;
  const [kills, revives] = [count(1), count(2)];
  const seconds = Math.max(1, Math.ceil(play.span / 1000));
  const what = [kills > 0 && fill(kills === 1 ? L.play_kill : L.play_kills, kills), revives > 0 && fill(L.play_revives, revives)].filter(Boolean).join(", ");
  return play.deeds.length > 1 ? fill(L.play_in, what, seconds) : what;
}

// The match on the card: the one before stays until the next one is there, and goes when that one can not be read
export const shownOf = (data, asked, failed) => (failed && data?.match.code !== asked ? null : data);

// What the council may turn a result into
export const possible = (a, b, need) => a >= 0 && b >= 0 && a <= need && b <= need && !(a === need && b === need);
