const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

export const fill = (text, values = {}) => String(text ?? "").replace(/\{(\w+)\}/g, (all, key) => (key in values ? String(values[key]) : all));

const two = (n) => String(n).padStart(2, "0");
const words = (text) => String(text ?? "").split(",").map((word) => word.trim());
const minutes = (seconds) => Math.max(0, Math.floor((Number(seconds) || 0) / 60));

// 2 h 41 min
export function long(seconds, L) {
  const all = minutes(seconds);
  return all < 60 ? fill(L.minutes, { m: all }) : fill(L.hours_minutes, { h: num(all / 60), m: two(all % 60) });
}

// 18:20 h
export const clock = (seconds, L) => fill(L.clock, { h: num(minutes(seconds) / 60), m: two(minutes(seconds) % 60) });

// The hours alone. Few of them have one place more
export function hours(seconds) {
  const all = Math.max(0, Number(seconds) || 0) / 3600;
  return all > 0 && all < 9.95 ? String(Math.round(all * 10) / 10) : num(Math.round(all));
}

const day = (date) => new Date(date.getFullYear(), date.getMonth(), date.getDate());
const back = (from, to) => Math.round((day(to) - day(from)) / 86400000);

export function date(at, now, L) {
  const then = new Date(at * 1000);
  const values = { d: then.getDate(), month: words(L.months)[then.getMonth()], year: then.getFullYear() + (Number(L.year_offset) || 0) };
  return fill(then.getFullYear() === new Date(now * 1000).getFullYear() ? L.date : L.date_year, values);
}

export const time = (at) => `${two(new Date(at * 1000).getHours())}:${two(new Date(at * 1000).getMinutes())}`;

// Today 18:30, Yesterday 23:10, 12 Dec 20:15
export function when(at, now, L) {
  const ago = back(new Date(at * 1000), new Date(now * 1000));
  const name = ago === 0 ? L.today : ago === 1 ? L.yesterday : date(at, now, L);
  return fill(L.day_time, { day: name, time: time(at) });
}

// Only the time for what happened today
export const short = (at, now, L) => (back(new Date(at * 1000), new Date(now * 1000)) === 0 ? time(at) : date(at, now, L));

// The middle of a day has the same name on every clock
export const weekday = (from, to, L) => words(L.weekdays)[new Date(((from + to) / 2) * 1000).getDay()];

export function initials(name) {
  const parts = String(name ?? "").split(/\s+/).filter(Boolean);
  // A vowel that is written before its letter does not stand for a name
  const first = (word) => [...(word ?? "")].find((sign) => /[\p{L}\p{N}]/u.test(sign) && !/[เแโใไ]/.test(sign)) ?? "";
  return (first(parts[0]) + (parts.length > 1 ? first(parts.at(-1)) : "")).toLocaleUpperCase();
}

// "share 60 50,s2 1500 1700": the rule, what it was and what it is
function ruled(text, rank, L) {
  const names = { share: L.rule_share, perCase: L.rule_case, bonus: L.log_fast, fund: L.rule_fund };
  return String(text ?? "").split(",").filter(Boolean).map((part) => {
    const [key, old, next] = part.split(" ");
    const say = (n) => (key === "share" || key === "fund" ? fill(L.percent, { n }) : num(n));
    return fill(L.log_rule, { rule: names[key] ?? fill(L.rule_salary, { rank: rank(Number(key.slice(1))) }), old: say(old), new: say(next) });
  }).join(", ");
}

const OWN = { joined: "log_joined", rank: "log_rank", kicked: "log_kicked", quit: "log_quit", changed: "log_changed", on: "log_on", extra: "log_extra", rules: "log_rules", paid: "log_paid" };
const BY = { joined: "log_invited", rank: "log_rank_by", kicked: "log_kicked_by", extra: "log_extra_by", paid: "log_paid_by" };

// Who, and what they did. The reason stands apart
export function happened(line, rank, L, currency = "$") {
  const values = { name: line.about, rank: rank(line.a), time: long(line.a, L), n: num(line.b), money: currency + num(Math.abs(line.a)) };
  const by = line.by && BY[line.kind];
  let key = by || (line.kind === "off" ? `log_off${line.why && line.why !== "off" ? `_${line.why}` : ""}` : OWN[line.kind]);
  if (line.kind === "extra" && line.a < 0) key = by ? "log_extra_less_by" : "log_extra_less";
  return { who: (by ? line.by : line.about) || L.tab_pay, what: fill(L[key], values), reason: line.kind === "rules" ? ruled(line.reason, rank, L) : (line.reason ?? "") };
}
