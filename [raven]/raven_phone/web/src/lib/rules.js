export const digits = (text) => String(text ?? "").replace(/\D/g, "");

export function showNumber(number, pattern) {
  const places = pattern.replace(/[^#\d]/g, "").length;
  if (!number || number.length !== places) return number || "";
  let at = 0;
  return pattern.replace(/[#\d]/g, () => number[at++]);
}

export function fill(text, ...values) {
  let at = 0;
  return String(text ?? "").replace(/%s/g, () => values[at++] ?? "");
}

// People under the first letter of their name, each letter once. A Thai vowel written in front is not the letter
export function byLetter(people, locale) {
  const groups = new Map();
  for (const one of people) {
    const letter = ([...one.name].find((v) => /[\p{L}\p{N}]/u.test(v) && !/[เแโใไ]/.test(v)) || "#").toUpperCase();
    if (!groups.has(letter)) groups.set(letter, { letter, people: [] });
    groups.get(letter).people.push(one);
  }
  return [...groups.values()].sort((a, b) => Number(a.letter === "#") - Number(b.letter === "#") || a.letter.localeCompare(b.letter, locale));
}

export const two = (n) => String(n).padStart(2, "0");

export function clockText(minutes, hour24 = true) {
  const m = ((Math.floor(minutes) % 1440) + 1440) % 1440;
  const h = Math.floor(m / 60);
  return hour24 ? `${two(h)}:${two(m % 60)}` : `${h % 12 || 12}:${two(m % 60)}`;
}

export function clockOf(at, hour24 = true) {
  const d = new Date(at);
  return clockText(d.getHours() * 60 + d.getMinutes(), hour24);
}

export function spanText(ms, tenths = false) {
  const all = Math.max(0, ms);
  const s = Math.floor(all / 1000);
  const h = Math.floor(s / 3600);
  const head = h > 0 ? `${h}:${two(Math.floor(s / 60) % 60)}` : two(Math.floor(s / 60));
  return `${head}:${two(s % 60)}${tenths ? `.${two(Math.floor(all / 10) % 100)}` : ""}`;
}

// Whether minute is within a plan that may go over midnight
export function within(minute, from, to) {
  if (from === to) return false;
  return from < to ? minute >= from && minute < to : minute >= from || minute < to;
}

// Turned on by hand, for ever or until a time
export const quietByHand = (quiet, now) => quiet.on && (!quiet.until || now < quiet.until);

// The plan belongs to the day it begins on, also after midnight
export function quietByPlan(quiet, now) {
  const d = new Date(now);
  const minute = d.getHours() * 60 + d.getMinutes();
  if (!within(minute, quiet.from, quiet.to)) return false;
  const day = quiet.from > quiet.to && minute < quiet.to ? (d.getDay() + 6) % 7 : d.getDay();
  return ((quiet.days ?? 127) & (1 << day)) > 0;
}

export const isQuiet = (quiet, now) => quietByHand(quiet, now) || quietByPlan(quiet, now);

// Who still rings while it is quiet. contact is null for somebody who is not in the contacts, second is a second call right after the first
export function ringsThrough(quiet, contact, second) {
  if (quiet.calls === 3 || (quiet.calls === 2 && contact) || (quiet.calls === 1 && contact?.star)) return true;
  return quiet.again && second;
}

// What a notification of an app may do: OFF is nothing at all, the others take one thing away
export const OFF = 1;
export const NO_SOUND = 2;
export const NO_TEXT = 4;
export const NO_BANNER = 8;

// days is a bit for each weekday, Sunday first. 0 rings once
export function nextRing(alarm, now) {
  const at = new Date(now);
  at.setHours(Math.floor(alarm.at / 60), alarm.at % 60, 0, 0);
  for (let i = 0; i < 8; i++) {
    if (at.getTime() > now && (!alarm.days || alarm.days & (1 << at.getDay()))) return at.getTime();
    at.setDate(at.getDate() + 1);
  }
  return null;
}

// Whether the clock of the city went over the alarm since the last look. A jump of the clock of more than an hour rings nothing
export function passed(at, before, minute) {
  if (before == null || before === minute) return false;
  const gone = (minute - before + 1440) % 1440;
  const need = (at - before + 1440) % 1440;
  return gone <= 60 && need > 0 && need <= gone;
}

export function jobOk(jobs, job) {
  const names = jobs ? Object.keys(jobs) : [];
  if (names.length === 0) return true;
  return !!job && jobs[job.name] !== undefined && job.grade >= jobs[job.name];
}

export function isInstalled(app, s) {
  if (app.keep) return true;
  return app.preinstalled ? !s.gone.includes(app.id) : s.apps.includes(app.id);
}

export const PER_PAGE = 20;
export const FIRST_PAGE = 16;
const room = (i, widgets) => (i === 0 && widgets ? FIRST_PAGE : PER_PAGE);

// Where every app is: what is not on the phone any more goes, what is new comes last, and a full page moves on to the next one
export function layout(s, ids) {
  const here = new Set(ids.filter((id) => !s.away.includes(id)));
  const take = (list) => list.filter((id) => here.has(id) && here.delete(id));
  const dock = take(s.dock).slice(0, 4);
  const pages = s.pages.map(take);
  const rest = [...here];
  const out = [];
  let over = [];
  for (let i = 0; i < pages.length || over.length || rest.length; i++) {
    const most = room(i, s.widgets);
    const page = [...over, ...(pages[i] || [])];
    while (page.length < most && rest.length && i >= pages.length - 1) page.push(rest.shift());
    over = page.splice(most);
    if (page.length || i === 0) out.push(page);
    if (i > 8) break;
  }
  return { dock, pages: out.length ? out : [[]] };
}

// Moves an app to a place on a page, or to the dock with page = "dock"
export function move(place, id, page, index) {
  const dock = place.dock.filter((v) => v !== id);
  const pages = place.pages.map((list) => list.filter((v) => v !== id));
  if (page === "dock") {
    if (dock.length >= 4) return place;
    dock.splice(Math.min(index, dock.length), 0, id);
  } else {
    while (pages.length <= page) pages.push([]);
    pages[page].splice(Math.min(index, pages[page].length), 0, id);
  }
  return { dock, pages };
}

export function fit(width, height, side) {
  const k = Math.min(1, side / Math.max(width, height));
  return { width: Math.max(1, Math.round(width * k)), height: Math.max(1, Math.round(height * k)) };
}

// The coldest at 5, the warmest at 15
export function warmth(low, high, minute) {
  const m = ((minute % 1440) + 1440) % 1440;
  const from5 = (m - 300 + 1440) % 1440;
  const t = from5 <= 600 ? (1 - Math.cos((Math.PI * from5) / 600)) / 2 : (1 + Math.cos((Math.PI * (from5 - 600)) / 840)) / 2;
  return low + (high - low) * t;
}

// The forecast as one entry for each hour. sky turns the name of a weather into what the phone draws
export function hoursAhead(forecast, sky) {
  return forecast.degrees.map((degrees, i) => ({ at: (forecast.first + i * 3600) * 1000, degrees, rain: forecast.rain[i] ?? 0, sky: sky(forecast.names[forecast.sky[i] - 1]) }));
}

const WET = ["storm", "snow", "rain"];
// The days of the one who looks at it. Three hours of rain make a rainy day, otherwise it is what most of the day looks like
export function daysAhead(hours, now, most) {
  const out = new Map();
  const start = new Date(now).setHours(0, 0, 0, 0);
  for (const h of hours) {
    if (h.at < start) continue;
    const at = new Date(h.at).setHours(0, 0, 0, 0);
    if (!out.has(at)) out.set(at, { at, low: h.degrees, high: h.degrees, rain: 0, count: {}, hours: 0 });
    const d = out.get(at);
    d.low = Math.min(d.low, h.degrees);
    d.high = Math.max(d.high, h.degrees);
    d.rain = Math.max(d.rain, h.rain);
    d.count[h.sky] = (d.count[h.sky] || 0) + 1;
    d.hours += 1;
  }
  return [...out.values()].filter((d, i) => i === 0 || d.hours >= 12).slice(0, most).map(({ count, hours: _, ...d }) => {
    const wet = WET.find((sky) => count[sky] >= 3);
    return { ...d, sky: wet || Object.entries(count).sort((a, b) => b[1] - a[1])[0][0] };
  });
}

const OPS = { "+": 1, "-": 1, "×": 2, "÷": 2 };
const tidy = (n) => Number(n.toPrecision(12));

// parts is a list of numbers as text and signs: ["12", "+", "3"]. null when it can not be worked out
export function reckon(parts) {
  const values = [];
  const signs = [];
  const apply = () => {
    const b = values.pop();
    const a = values.pop();
    const op = signs.pop();
    values.push(op === "+" ? a + b : op === "-" ? a - b : op === "×" ? a * b : a / b);
  };
  const list = OPS[parts[parts.length - 1]] ? parts.slice(0, -1) : parts;
  for (const part of list) {
    if (OPS[part]) {
      while (signs.length && OPS[signs[signs.length - 1]] >= OPS[part]) apply();
      signs.push(part);
    } else values.push(Number(part));
  }
  while (signs.length) apply();
  const value = tidy(values[0] ?? 0);
  return Number.isFinite(value) ? value : null;
}

export function press(parts, key) {
  const list = [...parts];
  const last = list[list.length - 1];
  const open = last !== undefined && !OPS[last];
  if (/^\d$/.test(key)) {
    if (!open) list.push(key);
    else if (last.replace(/\D/g, "").length < 12) list[list.length - 1] = last === "0" ? key : last === "-0" ? `-${key}` : last + key;
  } else if (key === ".") {
    if (!open) list.push("0.");
    else if (!last.includes(".")) list[list.length - 1] = `${last}.`;
  } else if (OPS[key]) {
    if (!list.length) list.push("0");
    if (open || !last) list.push(key);
    else list[list.length - 1] = key;
  } else if (key === "sign") {
    if (open) list[list.length - 1] = last.startsWith("-") ? last.slice(1) : `-${last}`;
  } else if (key === "%") {
    if (!open) return list;
    // 200 + 10 % is 10 percent of 200, the way shops count
    const before = list.length > 2 && OPS[list[list.length - 2]] === 1 ? reckon(list.slice(0, -2)) : null;
    list[list.length - 1] = String(tidy(before === null ? Number(last) / 100 : (before * Number(last)) / 100));
  } else if (key === "back") {
    if (open && last.length > 1 && last !== "-0" && !/^-\d$/.test(last)) list[list.length - 1] = last.slice(0, -1);
    else list.pop();
  }
  return list;
}

// Hours and minutes that are left, at least one minute. The clock of the page ticks once a second, so the last seconds of a minute do not count
export function restOf(ms) {
  const minutes = Math.max(1, Math.ceil((ms - 2000) / 60000));
  return [Math.floor(minutes / 60), minutes % 60];
}

export function groupDigits(text) {
  const [whole, rest] = String(text).split(".");
  if (/e/.test(text)) return String(text);
  const spaced = whole.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
  return rest === undefined ? spaced : `${spaced}.${rest}`;
}
