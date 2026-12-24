// Appointments without the page: when they come again, and the days of a month. shared/domain/plan.lua counts the same way
export const ONCE = 0;
export const DAILY = 1;
export const WEEKLY = 2;
export const MONTHLY = 3;
export const YEARLY = 4;
const DAY = 86400;

// The n-th time after the first, in seconds. The 31st is the last day in a shorter month
export function timeAt(plan, n) {
  if (!n || !plan.again) return plan.at;
  if (plan.again <= WEEKLY) return plan.at + n * (plan.again === WEEKLY ? 7 : 1) * DAY;
  const here = plan.at + plan.zone * 60;
  const d = new Date(here * 1000);
  const year = d.getUTCFullYear();
  const month = d.getUTCMonth() + n * (plan.again === YEARLY ? 12 : 1);
  const size = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
  return Date.UTC(year, month, Math.min(d.getUTCDate(), size)) / 1000 + (((here % DAY) + DAY) % DAY) - plan.zone * 60;
}

// Every time from from up to to, at most so many
export function times(plan, from, to, most = 400) {
  if (!plan.again) return plan.at >= from && plan.at < to ? [plan.at] : [];
  const step = [0, DAY, 7 * DAY, 31 * DAY, 366 * DAY][plan.again];
  const out = [];
  for (let n = Math.max(0, Math.floor((from - plan.at) / step)); out.length < most; n++) {
    const at = timeAt(plan, n);
    if (at >= to) break;
    if (at >= from) out.push(at);
  }
  return out;
}

export const nextTime = (plan, from) => times(plan, from, Infinity, 1)[0] ?? null;

export const dayKey = (d) => d.getFullYear() * 10000 + d.getMonth() * 100 + d.getDate();

// The weeks a month is drawn with, Monday first
export function monthDays(year, month) {
  const first = new Date(year, month, 1);
  const lead = (first.getDay() + 6) % 7;
  const count = Math.ceil((lead + new Date(year, month + 1, 0).getDate()) / 7) * 7;
  return Array.from({ length: count }, (_, i) => {
    const date = new Date(year, month, 1 - lead + i);
    return { date, key: dayKey(date), out: date.getMonth() !== first.getMonth() };
  });
}

// What is on each day: a map from the day to [{ plan, at }] in the order of the day
export function byDay(plans, from, to) {
  const out = new Map();
  for (const plan of plans) {
    for (const at of times(plan, from, to)) {
      const key = dayKey(new Date(at * 1000));
      if (!out.has(key)) out.set(key, []);
      out.get(key).push({ plan, at });
    }
  }
  for (const list of out.values()) list.sort((a, b) => a.at - b.at);
  return out;
}

export function coming(plans, now, most) {
  return plans
    .map((plan) => ({ plan, at: nextTime(plan, now) }))
    .filter((v) => v.at !== null)
    .sort((a, b) => a.at - b.at)
    .slice(0, most);
}
