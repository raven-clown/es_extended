// Matches for later. Days are numbers like 20261225 and times are minutes of the day, both by the clock of the server

import { fill } from "./text.js";

const DAY = 86400000;
const two = (n) => String(n).padStart(2, "0");
const utc = (day) => Date.UTC(Math.floor(day / 10000), (Math.floor(day / 100) % 100) - 1, day % 100);

export const hhmm = (minute) => `${two(Math.floor(minute / 60))}:${two(minute % 60)}`;
export const between = (from, to) => Math.round((utc(to) - utc(from)) / DAY);

export function shift(day, by) {
  const date = new Date(utc(day) + by * DAY);
  return date.getUTCFullYear() * 10000 + (date.getUTCMonth() + 1) * 100 + date.getUTCDate();
}

// Today, tomorrow, or Sun 27 Dec
export function dayText(day, today, L) {
  const far = between(today, day);
  if (far === 0) return L.today.charAt(0).toUpperCase() + L.today.slice(1);
  if (far === 1) return L.tomorrow;
  const date = new Date(utc(day));
  return `${L.weekdays.split(" ")[date.getUTCDay()]} ${date.getUTCDate()} ${L.months.split(" ")[date.getUTCMonth()]}`;
}

export function leftText(seconds, L) {
  const minutes = Math.max(1, Math.ceil(seconds / 60));
  return minutes < 60 ? fill(L.in_minutes, minutes) : fill(L.in_hours, Math.floor(minutes / 60), minutes % 60);
}

// The rows come in the order of their time
export function byDay(rows) {
  const out = [];
  for (const row of rows) {
    if (out.at(-1)?.day !== row.day) out.push({ day: row.day, rows: [] });
    out.at(-1).rows.push(row);
  }
  return out;
}

// "9", "930", "9:30" and "21.30" are times as well
export function minuteOf(text) {
  const [, hour, minute] = String(text).trim().match(/^(\d{1,2})[:. ]?(\d{2})?$/) ?? [];
  if (hour === undefined || Number(hour) > 23 || Number(minute ?? 0) > 59) return null;
  return Number(hour) * 60 + Number(minute ?? 0);
}

// What the page starts with: the next quarter of an hour that leaves time to come
export function soon(today, minute) {
  const at = Math.ceil((minute + 30) / 15) * 15;
  return { day: at >= 1440 ? shift(today, 1) : today, minute: at % 1440, note: "" };
}

export const over = (when, today, minute) => when.day < today || (when.day === today && when.minute <= minute);

// One press goes to the next quarter, and into the next day at midnight
export function step(when, by) {
  const at = by > 0 ? (Math.floor(when.minute / 15) + 1) * 15 : (Math.ceil(when.minute / 15) - 1) * 15;
  return { ...when, day: at < 0 ? shift(when.day, -1) : at >= 1440 ? shift(when.day, 1) : when.day, minute: (at + 1440) % 1440 };
}
