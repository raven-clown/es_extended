import assert from "node:assert/strict";
import { test } from "node:test";
import { EMPTY, ahead, below, changed, crew, days, listed, may, members, mine, opened, ranks, week } from "../src/lib/board.js";
import { change, every, rules } from "../src/lib/pay.js";
import { clock, happened, hours, initials, long, short, weekday, when } from "../src/lib/format.js";

const DAY = 86400;
const START = 1_000_000;
const DAYS = Array.from({ length: 8 }, (_, i) => START + i * DAY);
const NOW = DAYS[6] + 40_000;
const setup = { mark: "a", label: "Police", grades: [{ grade: 0, label: "Cadet" }, { grade: 2, label: "Officer" }, { grade: 5, label: "Chief" }], most: 60 };

const page = (more) => ({ setup, me: [1, 5, 127, 9], days: DAYS, count: 3, latest: [], crew: [], hours: { days: DAYS, sums: [0, 0, 0, 0, 0, 0, 100], all: true }, now: NOW, ...more });
const row = (n, more) => ({ n, name: `N${n}`, grade: 0, id: n, since: 0, from: 0, ...more });
const today = (board, now) => days(board, now).at(-1).seconds;

test("the time of whoever is on duty goes on, and ends once", () => {
  let board = opened(EMPTY, page({ crew: [row(2, { since: NOW - 60, from: NOW - 60 })] }));
  assert.equal(today(board, NOW), 160);
  assert.equal(today(board, NOW + 40), 200);
  board = changed(board, { rows: [row(2, { last: NOW + 40 })] }, NOW + 41);
  assert.equal(today(board, NOW + 500), 200);
  assert.equal(crew(board).length, 0);
  board = changed(board, { rows: [row(2, { last: NOW + 40 })] }, NOW + 42);
  assert.equal(today(board, NOW + 500), 200);
});

test("a pause that is over before the news came counts both parts and not the gap", () => {
  let board = opened(EMPTY, page({ crew: [row(2, { since: NOW, from: NOW })] }));
  board = changed(board, { rows: [row(2, { since: NOW, from: NOW + 50, last: NOW + 30 })] }, NOW + 50);
  assert.equal(today(board, NOW + 60), 100 + 30 + 10);
});

test("a shift over midnight is in both days", () => {
  const board = opened(EMPTY, page({ crew: [row(2, { since: DAYS[6] - 30, from: DAYS[6] - 30 })] }));
  const all = days(board, NOW);
  assert.deepEqual([all[5].seconds, all[6].seconds], [30, 100 + 40_000]);
});

test("who may only see their own hours gets only those", () => {
  const board = opened(EMPTY, page({ me: [2, 0, 1, 9], hours: { days: DAYS, sums: [0, 0, 0, 0, 0, 0, 5], all: false }, crew: [row(2, { since: NOW, from: NOW }), row(3, { since: NOW, from: NOW })] }));
  assert.equal(today(board, NOW + 10), 15);
  const after = changed(board, { rows: [row(3, { last: NOW + 10 })], gone: [3] }, NOW + 10);
  assert.equal(today(after, NOW + 10), 15);
  assert.equal(may(board, "log"), false);
  assert.equal(may(board, "see"), true);
});

test("somebody who is thrown out on duty leaves their hours behind", () => {
  const board = opened(EMPTY, page({ crew: [row(2, { since: NOW, from: NOW })] }));
  const after = changed(board, { gone: [2], count: 2 }, NOW + 25);
  assert.deepEqual([today(after, NOW + 900), after.rows.has(2), after.count], [125, false, 2]);
});

test("the week of a member goes on the same way", () => {
  let board = opened(EMPTY, page({ crew: [row(2, { since: NOW, from: NOW })] }));
  board = listed(board, { rows: [row(1), row(2, { since: NOW, from: NOW, week: 500 })], week: DAYS[3], now: NOW });
  assert.equal(week(board, board.rows.get(2), NOW + 20), 520);
  board = changed(board, { rows: [row(2, { last: NOW + 20 })] }, NOW + 20);
  assert.equal(week(board, board.rows.get(2), NOW + 90), 520);
  assert.equal(week(board, board.rows.get(1), NOW), null);
});

test("a list that already knows about the end of a shift does not lose its hours of the day", () => {
  let board = opened(EMPTY, page({ crew: [row(2, { since: NOW, from: NOW })] }));
  board = listed(board, { rows: [row(2, { last: NOW + 20, week: 20 })], week: DAYS[3], now: NOW + 21 });
  board = changed(board, { rows: [row(2, { last: NOW + 20 })] }, NOW + 21);
  assert.deepEqual([today(board, NOW + 90), week(board, board.rows.get(2), NOW + 90)], [120, 20]);
});

test("opening again keeps the members until the new ones come, but nobody on duty from before", () => {
  let board = opened(EMPTY, page({ crew: [row(2, { since: NOW, from: NOW })] }));
  board = listed(board, { rows: [row(1, { phone: "1" }), row(2, { since: NOW, from: NOW, phone: "2", week: 1 })], week: DAYS[3], now: NOW });
  const again = opened(board, page({ setup: undefined, crew: [row(1, { since: NOW, from: NOW })] }));
  assert.deepEqual([again.listed, again.stale, crew(again).map((entry) => entry.n), again.rows.get(2).phone, again.setup.label], [true, true, [1], "2", "Police"]);
  assert.equal(today(again, NOW + 5), 105);
  const other = opened(board, page({ setup: { ...setup, mark: "b" } }));
  assert.deepEqual([other.listed, other.rows.size], [false, 0]);
});

test("somebody new makes the list old, a new rank does not", () => {
  let board = listed(opened(EMPTY, page()), { rows: [row(1), row(2)], week: DAYS[3], now: NOW });
  board = changed(board, { rows: [row(2, { grade: 2 })], me: [1, 2, 1, 9] }, NOW);
  assert.deepEqual([board.stale, board.rows.get(2).grade, board.me.grade], [false, 2, 2]);
  assert.equal(changed(board, { rows: [row(7)] }, NOW).stale, true);
});

test("the last lines stay five, the newest on top, and none is there twice", () => {
  const line = (id, kind = "on") => ({ id, kind });
  const board = opened(EMPTY, page({ latest: [5, 4, 3, 2, 1].map((id) => line(id)) }));
  assert.deepEqual(changed(board, { lines: [line(5), line(6), line(7)] }, NOW).latest.map((entry) => entry.id), [7, 6, 5, 4, 3]);
  assert.deepEqual(ahead([line(1)], [line(2, "rank"), line(3)], "people").map((entry) => entry.id), [2, 1]);
  assert.deepEqual(ahead([line(1)], [line(2, "rank"), line(3)], "duty").map((entry) => entry.id), [3, 1]);
});

test("nobody is found by a number while the phone is not running", () => {
  const rows = [row(1, { phone: "081 552" })];
  const found = (phone) => members(listed(opened(EMPTY, page({ phone })), { rows, week: DAYS[3], now: NOW }), { search: "0815" }, NOW).length;
  assert.deepEqual([found(true), found(undefined)], [1, 0]);
});

test("sorting and searching", () => {
  let board = opened(EMPTY, page({ phone: true }));
  const rows = [row(1, { name: "Mara Holt", grade: 5, week: 5, phone: "081 552" }), row(2, { name: "Kit Arden", grade: 2, week: 50, last: 100 }), row(3, { name: "Anna 081", grade: 2, week: 7, since: 1, last: 5 })];
  board = listed(board, { rows, week: DAYS[3], now: NOW });
  const names = (options) => members(board, options, NOW).map((entry) => entry.n);
  assert.deepEqual(names({ sort: "rank" }), [1, 3, 2]);
  assert.deepEqual(names({ sort: "name" }), [3, 2, 1]);
  assert.deepEqual(names({ sort: "hours" }), [2, 3, 1]);
  assert.deepEqual(names({ sort: "last" }), [3, 2, 1]);
  assert.deepEqual(names({ search: "ho MAR" }), [1]);
  assert.deepEqual(names({ search: "081-5" }), [1]);
  assert.deepEqual(names({ search: " " }).length, 3);
  assert.deepEqual(names({ search: "zzz" }), []);
  assert.equal(mine(board).n, 1);
});

test("ranks from the highest down, counted in steps and not in numbers", () => {
  const board = opened(EMPTY, page({ me: [1, 5, 127, 9] }));
  assert.deepEqual(ranks(board, row(2, { grade: 0 })).map((step) => [step.grade, step.steps, step.now, step.over]), [[5, 2, false, 0], [2, 1, false, -3], [0, 0, true, -5]]);
  assert.equal(below(board, row(2, { grade: 5 })), false);
  assert.equal(below(board, row(1, { grade: 0 })), false);
  assert.equal(below(board, row(2, { grade: 2 })), true);
  // Somebody whose rank was taken out of the framework
  assert.equal(ranks(board, row(2, { grade: 9 })).filter((step) => step.now).length, 0);
});

const L = {
  minutes: "{m} min", hours_minutes: "{h} h {m} min", clock: "{h}:{m} h", today: "Today", yesterday: "Yesterday", day_time: "{day} {time}", date: "{d} {month}", date_year: "{d} {month} {year}",
  weekdays: "Sun, Mon, Tue, Wed, Thu, Fri, Sat", months: "Jan, Feb, Mar, Apr, May, Jun, Jul, Aug, Sep, Oct, Nov, Dec", year_offset: "543",
  log_rank: "is {rank}", log_rank_by: "made {name} {rank}", log_off: "off {time}", log_off_idle: "idle {time}", log_on: "on",
};
const moment = (...parts) => new Date(...parts).getTime() / 1000;

test("times are written as people say them", () => {
  assert.deepEqual([long(59, L), long(3540, L), long(9660, L), long(-5, L), clock(480, L), clock(66000, L)], ["0 min", "59 min", "2 h 41 min", "0 min", "0:08 h", "18:20 h"]);
  assert.deepEqual([hours(0), hours(1800), hours(3600), hours(35900), hours(5_000_000)], ["0", "0.5", "1", "10", "1,389"]);
  const now = moment(2026, 2, 1, 0, 30);
  assert.equal(when(moment(2026, 2, 1, 0, 5), now, L), "Today 00:05");
  assert.equal(when(moment(2026, 1, 28, 23, 10), now, L), "Yesterday 23:10");
  assert.equal(when(moment(2025, 11, 12, 20, 15), now, L), "12 Dec 2568 20:15");
  assert.equal(short(moment(2026, 1, 28, 23, 10), now, L), "28 Feb");
  assert.equal(weekday(moment(2026, 11, 25), moment(2026, 11, 26), L), "Fri");
});

test("initials, also of names in Thai", () => {
  assert.deepEqual([initials("Mara van Holt"), initials("ann"), initials(""), initials("เมธัส กาญจน"), initials("  (Kit)  Arden ")], ["MH", "A", "", "มก", "KA"]);
});

test("a line of the history names who did it", () => {
  const rank = (grade) => `R${grade}`;
  assert.deepEqual(happened({ kind: "rank", about: "Kit", by: "Mara", a: 2 }, rank, L), { who: "Mara", what: "made Kit R2", reason: "" });
  assert.deepEqual(happened({ kind: "rank", about: "Kit", a: 2 }, rank, L), { who: "Kit", what: "is R2", reason: "" });
  assert.equal(happened({ kind: "off", about: "Kit", a: 120, why: "idle" }, rank, L).what, "idle 2 min");
  assert.equal(happened({ kind: "off", about: "Kit", a: 120, why: "off" }, rank, L).what, "off 2 min");
});

const P = {
  tab_pay: "Pay", log_extra: "gets {money} more", log_extra_less: "gets {money} less", log_extra_by: "gives {name} {money}", log_extra_less_by: "takes {money} from {name}", log_rules: "changed", log_paid: "{n} got {money}", log_paid_by: "paid {n} {money}",
  log_rule: "{rule}: {old} to {new}", log_fast: "Fast", percent: "{n} %", rule_share: "Share", rule_case: "Case", rule_fast: "Within {time}", rule_fund: "Fund", rule_salary: "Hour as {rank}", minutes: "{m} min", hours_minutes: "{h} h", seconds: "{n} s",
  weekdays: "Sun, Mon, Tue, Wed, Thu, Fri, Sat", every_day: "Daily {at}", every_week: "{day} {at}", every_month: "Day {n} {at}", every_never: "By hand",
};
const wages = { share: 60, perCase: 200, bonus: 150, fund: 10, salary: [{ grade: 0, value: 1000 }, { grade: 2, value: 1500 }] };
const paid = { rules: wages, every: "week", day: 7, at: "23:59", within: 180, most: { share: 100, perCase: 2000, bonus: 2000, salary: 5000, fund: 100 } };
const rank = (grade) => `R${grade}`;

test("the pay in the history", () => {
  const say = (line) => Object.values(happened({ a: 0, b: 0, about: "Kit", ...line }, rank, P));
  assert.deepEqual(say({ kind: "extra", a: -1500, by: "Mara", reason: "Late" }), ["Mara", "takes $1,500 from Kit", "Late"]);
  assert.deepEqual(say({ kind: "extra", a: 20 }), ["Kit", "gets $20 more", ""]);
  assert.deepEqual(say({ kind: "paid", a: 41235, b: 7, about: "" }), ["Pay", "7 got $41,235", ""]);
  assert.deepEqual(say({ kind: "rules", about: "Mara", by: "Mara", reason: "share 50 60,s2 1500 1700,bonus 1 2" }), ["Mara", "changed", "Share: 50 % to 60 %, Hour as R2: 1,500 to 1,700, Fast: 1 to 2"]);
  const line = (id, kind) => ({ id, kind });
  assert.deepEqual(["all", "people", "duty", "pay"].map((filter) => ahead([], [line(1, "on"), line(2, "paid"), line(3, "rank")], filter).map((row) => row.id)), [[3, 2, 1], [3], [1], [2]]);
});

test("only the rules that are other ones are sent, and none that is too high", () => {
  const all = rules({ ...paid, coming: { ...wages, share: 50 } }, true, rank, P);
  assert.deepEqual(all.map((rule) => [rule.key, rule.value, rule.next]), [["share", 60, 50], ["perCase", 200, 200], ["bonus", 150, 150], ["fund", 10, 10], ["s2", 1500, 1500], ["s0", 1000, 1000]]);
  const typed = { share: "50", perCase: "0250", bonus: "150", fund: "10", s2: "1700", s0: "1000" };
  assert.equal(change(all, typed), "perCase 250,s2 1700");
  assert.equal(change(all, { share: "50" }), "");
  // Somebody else changed the share since this was opened
  assert.equal(change(all, { share: "60", fund: "12" }, { share: "60", fund: "10" }), "fund 12");
  for (const bad of ["", "101", "-1", "1.5", "x"]) assert.equal(change(all, { ...typed, share: bad }), null);
  assert.deepEqual(rules(paid, false, rank, P).map((rule) => rule.key), ["fund", "s2", "s0"]);
  assert.deepEqual(rules({ ...paid, within: 0 }, true, rank, P).some((rule) => rule.key === "bonus"), false);
});

test("when it is paid", () => {
  assert.deepEqual([paid, { ...paid, day: 1 }, { ...paid, every: "day" }, { ...paid, every: "month", day: 31 }, { ...paid, every: false }].map((page) => every(page, P)), ["Sun 23:59", "Mon 23:59", "Daily 23:59", "Day 31 23:59", "By hand"]);
});

test("what stays of a run is nothing when the account could not pay all of it", async () => {
  const { stays } = await import("../src/lib/pay.js");
  const row = (total, pay) => ({ total, pay });
  assert.equal(stays(1000, [row(300, 300), row(200, 200)]), 500);
  assert.equal(stays(100, [row(300, 300), row(200, 200)]), -400);
  assert.equal(stays(1000, [row(300, 186), row(200, 124)]), 0);
  assert.equal(stays(100, [row(300, 186), row(200, 124)]), -210);
  // Who owes gets nothing, that is not an account without money
  assert.equal(stays(1000, [row(300, 300), row(-50, 0)]), 700);
  assert.equal(stays(undefined, []), 0);
});
