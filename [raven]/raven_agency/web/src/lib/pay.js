import { list } from "./board.js";
import { fill, long, num } from "./format.js";

// What a line of a run can be, see shared/domain/pay.lua
export const STATE = { open: 1, paid: 2, short: 3, lost: 4, shown: 5 };

const SUMS = ["cases", "share", "bonus", "seconds", "salary", "cut", "pay"];

export function sums(rows) {
  const all = Object.fromEntries(SUMS.map((key) => [key, 0]));
  for (const row of rows) for (const key of SUMS) all[key] += row[key] ?? 0;
  return all;
}

// What a run leaves of the bills in the account, below 0 when it takes more than they brought. An account that could not pay all of it has nothing left
export function stays(income, rows) {
  const left = (income ?? 0) - sums(rows).pay;
  return rows.some((row) => row.pay < Math.max(0, row.total)) ? Math.min(0, left) : left;
}

export const other = (row) => (row.extra ?? 0) + (row.carried ?? 0);

export const byPay = (rows) => [...list(rows)].sort((a, b) => b.pay - a.pay || b.total - a.total || a.name.localeCompare(b.name) || a.n - b.n);

// Every rule on its own, as the panel lists them. key is how the server calls it
export function rules(page, work, rank, L) {
  const time = page.within < 60 ? fill(L.seconds, { n: page.within }) : long(page.within, L);
  const entry = (key, label, read, most, percent = false) => ({ key, label, percent, most, value: read(page.rules), next: page.coming ? read(page.coming) : read(page.rules) });
  return [
    ...(work ? [entry("share", L.rule_share, (now) => now.share, page.most.share, true), entry("perCase", L.rule_case, (now) => now.perCase, page.most.perCase)] : []),
    ...(work && page.within > 0 ? [entry("bonus", fill(L.rule_fast, { time }), (now) => now.bonus, page.most.bonus)] : []),
    entry("fund", L.rule_fund, (now) => now.fund, page.most.fund, true),
    ...list(page.rules.salary).map(({ grade }, i) => entry(`s${grade}`, fill(L.rule_salary, { rank: rank(grade) }), (now) => list(now.salary)[i]?.value ?? 0, page.most.salary)).reverse(),
  ];
}

export const shown = (rule, value, L) => (rule.percent ? fill(L.percent, { n: value }) : num(value));

// "share 50,s2 1700" out of what was typed. null when something can not be, "" when nothing is another one. before is what stood there when
// typing began, so a rule somebody else changed meanwhile is not set back
export function change(all, typed, before = {}) {
  const parts = [];
  for (const rule of all) {
    const text = typed[rule.key];
    if (text === undefined) continue;
    if (!/^\d{1,9}$/.test(text) || Number(text) > rule.most) return null;
    if (Number(text) !== Number(before[rule.key] ?? rule.next)) parts.push(`${rule.key} ${Number(text)}`);
  }
  return parts.join(",");
}

const DAYS = (L) => L.weekdays.split(",").map((word) => word.trim());

export function every(page, L) {
  if (page.every === "day") return fill(L.every_day, { at: page.at });
  if (page.every === "week") return fill(L.every_week, { day: DAYS(L)[page.day % 7], at: page.at });
  if (page.every === "month") return fill(L.every_month, { n: page.day, at: page.at });
  return L.every_never;
}
