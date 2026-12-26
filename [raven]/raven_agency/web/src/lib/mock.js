import source from "@locale?raw";
import { useMock } from "./agency.svelte.js";

// Only for `npm run dev`. ?page=members|pay|history, and invite, long, many, empty, low (a low rank), nobank, noshifts, nohistory, nophone, failed, off,
// anywhere, nowork, poor, norun, nopay, coming, extras, paying, slow=<ms>, closed

const at = source.indexOf("Config.Locale.ui");
const locale = Object.fromEntries([...source.slice(at).matchAll(/^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([, key, text]) => [key, text]));
const thai = /[ก-๛]/.test(locale.close);
const pick = (en, th) => (thai ? th : en);

const query = new URLSearchParams(location.search);
const has = (name) => query.has(name);
const slow = Number(query.get("slow") ?? 60);

export const config = {
  locale, currency: "$", bank: !has("nobank"), history: !has("nohistory"), shifts: !has("noshifts"), phone: !has("nophone"), button: true, points: true,
  invite: { near: true, id: true }, rank: true, kick: true, quit: true, pay: has("nopay") ? false : { now: true, extras: true, rules: true }, least: 3, most: 100, side: query.get("side") ?? "right", top: 36,
};

const now = Math.floor(Date.now() / 1000);
const midnight = new Date().setHours(0, 0, 0, 0) / 1000;
const MIN = 60;
const HOUR = 3600;
const DAY = 86400;

const labels = pick(["Cadet", "Officer", "Senior Officer", "Corporal", "Sergeant", "Lieutenant", "Captain", "Chief"], ["พลตำรวจ", "สิบตำรวจตรี", "สิบตำรวจเอก", "จ่าสิบตำรวจ", "ร้อยตำรวจตรี", "ร้อยตำรวจเอก", "สารวัตร", "ผู้กำกับ"]);
if (has("long")) labels[6] = pick("Deputy Commissioner of the Northern Harbour District", "รองผู้บัญชาการประจำสถานีตำรวจท่าเรือฝั่งเหนือและหมู่เกาะ");
const grades = labels.map((label, grade) => ({ label, grade }));

const LONG = [pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"), pick("Bartholomew Wolfeschlegelstein", "พงศ์พิพัฒน์อนันต์ ศิริโชติวัฒนานุกูล")];
const PEOPLE = [
  ["Mara Holt", 7, 161, 18, 0], ["Joel Reyes", 6, 118, 13, 0], ["Nora Vance", 5, 72, 20, 0], ["Rosa Imani", 4, 0, 12, now - 3 * HOUR], ["Kit Arden", 3, 46, 9, 0], ["Reed Colby", 2, 0, 7, midnight - 50 * MIN],
  ["Tess Orman", 1, 0, 3.5, midnight - 138 * MIN], ["Theo Lang", 0, 8, 0, 0], ["Hugo Lane", 0, 0, 0, now - 13 * DAY], ["Ivy Marsh", 0, 0, 0, 0],
];
const people = PEOPLE.map(([name, grade, minutes, week, last], i) => ({
  n: i + 1, name: has("long") && i < 2 ? LONG[i] : name, grade, id: minutes ? i + 11 : 0, since: minutes && !has("empty") ? now - minutes * MIN : 0, from: minutes && !has("empty") ? now - minutes * MIN : 0,
  last: last || undefined, week: week * HOUR, phone: `081 552 01${10 + i * 7}`,
}));
if (has("many")) {
  const first = ["Aruni", "Dex", "Lena", "Pim", "Cole", "Marisa", "Owen", "June", "Silas", "Wren"];
  const second = ["Page", "Rowan", "Frost", "Hollis", "Harker", "Quinn", "Blythe", "Sato", "Mercer", "Doyle"];
  for (let i = 0; i < 390; i += 1) {
    const on = i % 9 === 0;
    people.push({ n: 100 + i, name: `${first[i % 10]} ${second[Math.floor(i / 10) % 10]}`, grade: i % 5, id: on ? 200 + i : 0, since: on ? now - (i + 9) * 40 : 0, from: on ? now - (i + 9) * 40 : 0, last: on ? undefined : now - i * 5000, week: (i * 977) % 90000, phone: `082 ${100 + i} 0${100 + i}` });
  }
}
const crowd = new Map((has("empty") ? people.slice(0, 1) : people).map((row) => [row.n, row]));
const mine = has("low") ? 8 : 1;
const bits = has("low") ? 1 : 255;
if (has("off")) Object.assign(crowd.get(mine), { since: 0, from: 0 });

let number = 500;
const line = (ago, kind, about, more) => ({ id: (number -= 1), at: now - ago * MIN, kind, about, a: 0, b: 0, ...more });
const story = [
  ...(has("nopay") ? [] : [line(2, "extra", "Reed Colby", { by: "Mara Holt", a: 2500, reason: pick("Three nights in a row", "เข้าเวรดึกสามคืนติด") }), line(3, "rules", "Mara Holt", { reason: "share 50 60,s4 1700 1800" }), line(4, "paid", "", { a: 41235, b: 7 })]),
  line(6, "rank", "Kit Arden", { by: "Mara Holt", a: 3, b: 2 }), line(8, "on", "Theo Lang"), line(14, "joined", "Theo Lang", { by: "Joel Reyes", a: 0 }), line(180, "off", "Rosa Imani", { a: 11040 }), line(300, "on", "Rosa Imani"),
  line(900, "kicked", "Sam Dorn", { by: "Mara Holt", b: 1, reason: pick("Never came to a briefing in three weeks", "ไม่มาเข้าประชุมเลยสามสัปดาห์") }), line(1500, "off", "Reed Colby", { a: 5400, why: "idle" }),
  line(1600, "quit", "Lena Frost", { b: 2 }), line(2900, "off", "Tess Orman", { a: 7300, why: "gone" }), line(3000, "rank", "Reed Colby", { a: 2, b: 3 }), line(4400, "changed", "Cole Harker", { b: 1 }), line(9000, "off", "Hugo Lane", { a: 260, why: "left" }),
];
if (has("long")) story[0].by = LONG[0];
story.sort((a, b) => b.at - a.at);
story.forEach((entry, i) => (entry.id = 500 - i));
for (let i = 0; i < 160; i += 1) story.push(line(9100 + i * 200, i % 2 ? "on" : "off", PEOPLE[i % 10][0], { a: 3000 + i * 60 }));

let take = () => {};
const part = (row) => ({ on: 3, off: 3, extra: 4, rules: 4, paid: 4 })[row.kind] ?? 2;

function board() {
  const sums = has("empty") ? [0, 0, 0, 0, 0, 0, 0] : [88, 94, 52, 47, 58, 61, 24].map((h) => h * HOUR * (has("low") ? 0.03 : 1));
  const failed = has("failed");
  return {
    setup: { mark: "a", label: has("long") ? pick("Northern Harbour Police Department", "สถานีตำรวจท่าเรือฝั่งเหนือ") : pick("Police", "ตำรวจ"), grades, duty: true, most: has("many") ? 500 : 60, pay: !has("nopay"), work: !has("nowork"), anywhere: has("anywhere"), leaveAnywhere: true },
    phone: !has("nophone"), me: [mine, crowd.get(mine).grade, bits, 11], count: failed ? undefined : crowd.size, money: has("low") || has("nobank") ? undefined : has("long") ? 984512849100 : 1284500,
    hours: { all: !has("low"), sums: failed ? undefined : sums, days: Array.from({ length: 8 }, (_, i) => midnight + (i - 6) * DAY) },
    latest: failed ? undefined : has("empty") ? [] : story.slice(0, 5), crew: [...crowd.values()].filter((row) => row.since > 0).map(({ week, phone, ...row }) => row), now: Math.floor(Date.now() / 1000),
  };
}

// The pay
const CASES = [21, 34, 18, 47, 29, 0, 12, 6, 0, 0];
const BILL = 4000;
const extras = new Map(has("extras") ? [[4, [{ at: now - 5000, amount: 2500, reason: pick("Three nights in a row", "เข้าเวรดึกสามคืนติด"), by: "Mara Holt" }, { at: now - 9000, amount: -800, reason: pick("Lost a car", "ทำรถหาย"), by: "Joel Reyes" }]]] : []);
const wages = { share: 60, perCase: 200, bonus: 150, fund: 10, salary: grades.map(({ grade }) => ({ grade, value: 1000 + Math.min(grade, 5) * 250 })) };
let coming = has("coming") ? { ...wages, share: 50, salary: wages.salary.map((entry, i) => (i > 5 ? { ...entry, value: 3000 } : entry)) } : undefined;
let closed = null;

function pays(back) {
  const all = [...crowd.values()].filter((row) => row.week > 0 || has("many")).map((row, i) => {
    const cases = has("nowork") ? 0 : (CASES[i] ?? i % 30) + (back ? 3 : 0);
    const salary = Math.floor((row.week / HOUR) * (1000 + Math.min(row.grade, 5) * 250));
    const share = (cases * BILL * wages.share) / 100;
    // Every second one was reached in time
    const bonus = cases * wages.perCase + Math.floor(cases / 2) * wages.bonus;
    const cut = Math.floor(((share + bonus + salary) * wages.fund) / 100);
    const extra = back ? 0 : (extras.get(row.n) ?? []).reduce((sum, entry) => sum + entry.amount, 0);
    const total = share + bonus + salary - cut + extra;
    return { n: row.n, name: row.name, cases, share, bonus, seconds: row.week, salary, extra, carried: 0, cut, total, pay: has("poor") ? Math.floor(total * 0.62) : total, state: has("paying") && i > 2 ? 1 : 2 };
  });
  return has("low") ? all.slice(3, 4).map((row) => ({ ...row, n: mine, name: crowd.get(mine).name })) : all;
}

const say = (value) => setTimeout(take, 100, { action: "news", value });

const ASKS = {
  members: () => ({ rows: [...crowd.values()].map((row) => ({ ...row })), week: midnight - 4 * DAY, now: Math.floor(Date.now() / 1000) }),
  member: ({ n }) => ({ joined: now - (n * 13 + 30) * DAY, rank: n === 5 ? now - 6 * MIN : n === 9 ? undefined : now - n * 3 * DAY, month: 41.3 * HOUR, total: 68 * HOUR + n * 300 }),
  log({ filter = 1, before }) {
    const rows = (has("empty") ? [] : story).filter((row) => (filter === 1 || filter === part(row)) && (!before || row.id < before));
    return { rows: rows.slice(0, 40), more: rows.length > 40 };
  },
  near: () => ({ rows: has("empty") ? [] : [[31, "Ivy Marsh"], [48, has("long") ? LONG[0] : "Pim Hollis"], [7, "Cole Harker"]] }),
  invite: ({ id }) => (id === 7 ? { failed: true } : {}),
  rank({ n, grade }) {
    const row = crowd.get(n);
    const by = crowd.get(mine).name;
    const next = { id: Date.now(), at: Math.floor(Date.now() / 1000), kind: "rank", by, about: row.name, a: grade, b: row.grade };
    row.grade = grade;
    story.unshift(next);
    say({ rows: [{ ...row, week: undefined, last: undefined }], lines: [next] });
    return {};
  },
  kick({ n, reason }) {
    const row = crowd.get(n);
    crowd.delete(n);
    const next = { id: Date.now(), at: Math.floor(Date.now() / 1000), kind: "kicked", by: crowd.get(mine).name, about: row.name, a: 0, b: row.grade, reason };
    story.unshift(next);
    say({ gone: [n], count: crowd.size, lines: [next] });
    return {};
  },
  quit: () => ({}),
  duty({ on }) {
    const row = crowd.get(mine);
    const at = Math.floor(Date.now() / 1000);
    const next = { id: Date.now(), at, kind: on ? "on" : "off", about: row.name, a: on ? 0 : at - row.since, b: 0 };
    Object.assign(row, { since: on ? at : 0, from: on ? at : 0, last: on ? row.last : at });
    story.unshift(next);
    say({ rows: [{ ...row, week: undefined }], lines: [next] });
    return {};
  },
  bank: () => ({}),
  pay({ last }) {
    const week = 7 * DAY;
    const from = midnight - 4 * DAY;
    const rows = has("empty") || (last && has("norun")) ? [] : pays(last && !closed);
    const cases = rows.reduce((sum, row) => sum + row.cases, 0);
    const out = { all: !has("low"), now, rules: wages, coming, due: from + week - MIN, every: "week", day: 7, at: "23:59", within: 180, most: { share: 100, perCase: 2000, bonus: 2000, salary: 5000, fund: 100, extra: 50000 }, bank: !has("nobank"), rows };
    if (last && has("norun")) return out;
    if (last) Object.assign(out, { from: from - week, till: from, over: has("paying") ? 0 : from + 4, by: closed ? "Mara Holt" : undefined });
    else Object.assign(out, { from, till: now, part: has("poor") ? 62 : undefined });
    if (!has("low")) Object.assign(out, { income: cases * BILL, cases });
    return out;
  },
  slip: ({ n, last }) => ({ rows: last ? [] : (extras.get(n) ?? []) }),
  paynow() {
    closed = true;
    return {};
  },
  extra({ n, amount, reason }) {
    extras.set(n, [{ at: Date.now() / 1000, amount, reason, by: crowd.get(mine).name }, ...(extras.get(n) ?? [])]);
    return {};
  },
  rules({ change }) {
    coming = structuredClone(coming ?? wages);
    for (const part of change.split(",")) {
      const [key, value] = part.split(" ");
      if (/^s\d/.test(key)) coming.salary.find((entry) => entry.grade === Number(key.slice(1))).value = Number(value);
      else coming[key] = Number(value);
    }
    return {};
  },
};

export function play(send) {
  take = send;
  useMock((name, options) => new Promise((done) => setTimeout(() => done(has("failed") ? { failed: true } : ASKS[name](options)), slow)));
  const open = (page) => take({ action: "open", value: { board: board(), page } });
  window.mock = { take, open, say, crowd };
  if (has("invite")) take({ action: "invite", value: { agency: has("long") ? pick("Northern Harbour Police Department", "สถานีตำรวจท่าเรือฝั่งเหนือ") : pick("Police", "ตำรวจ"), rank: labels[0], by: has("noname") ? undefined : has("long") ? LONG[0] : "Mara Holt", seconds: 20, yes: "E", no: "Q" } });
  else if (!has("closed")) open(query.get("page") ?? undefined);
}
