const PREMIUM = 100000;
const list = (value) => (Array.isArray(value) ? value : []);

// The rewards somebody has, as "slot:premium" and whether a part of it is still on its way
export function taken(codes) {
  const out = new Map();
  for (const code of list(codes)) {
    const value = Math.abs(code);
    const premium = value > PREMIUM;
    out.set(`${premium ? value - PREMIUM : value}:${premium ? 1 : 0}`, code < 0);
  }
  return out;
}

export function pageOf(raw, now) {
  const page = raw ?? {};
  const number = (value) => Number(value) || 0;
  return {
    at: now,
    seconds: number(page.seconds),
    left: number(page.left),
    days: number(page.days),
    played: number(page.played),
    first: number(page.first),
    length: number(page.length),
    streak: number(page.streak),
    base: number(page.base),
    pass: page.pass === true,
    still: page.still === true,
    today: taken(page.today),
    calendar: taken(page.calendar),
    steps: taken(page.steps),
  };
}

// Whole seconds since the page came
export const since = (page, now) => Math.max(0, Math.floor((now - page.at) / 1000));

// The time goes on while the window is open, up to the end of the day
export function clock(page, now) {
  const gone = Math.min(since(page, now), page.left);
  const more = page.still ? 0 : gone;
  return { seconds: page.seconds + more, played: page.played + more, left: page.left - gone };
}

// What somebody has of what a reward takes, as [have, need]
export function reach(kind, entry, page, time) {
  if (kind === "today") return [time.seconds, entry.slot * 60];
  if (kind === "streak") return [page.streak, page.base + entry.slot];
  return entry.hours ? [time.played, entry.hours * 3600] : [page.days, entry.days];
}

// "taken", "waits", "ready", "locked" or "open"
export function stateOf(kind, entry, premium, page, time) {
  const slot = kind === "streak" ? page.base + entry.slot : entry.slot;
  const had = { today: page.today, calendar: page.calendar, streak: page.steps }[kind].get(`${slot}:${premium ? 1 : 0}`);
  if (had !== undefined) return had ? "waits" : "taken";
  const [have, need] = reach(kind, entry, page, time);
  if ((premium || entry.premium) && !page.pass) return "locked";
  return have >= need ? "ready" : "open";
}

const two = (n) => String(n).padStart(2, "0");

export function hms(seconds) {
  const all = Math.max(0, Math.floor(seconds));
  return `${two(Math.floor(all / 3600))}:${two(Math.floor(all / 60) % 60)}:${two(all % 60)}`;
}

// 90 minutes as 1:30, whole hours as 2
export function hours(minutes) {
  const rest = minutes % 60;
  return rest ? `${Math.floor(minutes / 60)}:${two(rest)}` : String(minutes / 60);
}

// Hours with one digit, never more than there are
export const played = (seconds) => String(Math.floor(seconds / 360) / 10);

// A day counts from 1970
export function date(day, months) {
  const at = new Date(day * 86400000);
  return `${at.getUTCDate()} ${months[at.getUTCMonth()] ?? at.getUTCMonth() + 1}`;
}

// How far along the steps somebody is, from 0 to 1. The steps stand at the same distance, whatever number of days is between them
export function along(steps, days) {
  if (!steps.length) return 0;
  let from = 0;
  for (let i = 0; i < steps.length; i += 1) {
    const to = steps[i].slot;
    if (days < to) return (i + Math.max(0, (days - from) / (to - from))) / steps.length;
    from = to;
  }
  return 1;
}
