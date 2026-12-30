import board from "@board?raw";
import crimes from "@charges?raw";
import jail from "@jail?raw";
import source from "@locale?raw";
import { desk, useMock } from "./desk.svelte.js";

// Only for `npm run dev`. ?screen=board|alerts|card|jail|chase|curfew, view=charge|prisoners|records, and none, many, long, low (a rank that may do little), slow, broken,
// card=gang|tag|both|none|photo, mine, caller (an own case from the phone), taken

const pairs = (text) => Object.fromEntries([...text.matchAll(/^\s*(?:\["(\w+)"\]|(\w+))\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([, quoted, key, value]) => [quoted ?? key, value]));
const locale = pairs(source.slice(source.indexOf("ui = {")));
const kinds = [...board.slice(board.indexOf("Config.Kinds")).matchAll(/^\s*\{ id = "\w+", label = "([^"]+)"/gm)].map(([, label]) => label);

const thai = /[ก-๛]/.test(locale.title);
const pick = (en, th) => (thai ? th : en);
const LONG = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");
const query = new URLSearchParams(location.search);
const has = (name) => query.has(name);

const groupIds = [...crimes.slice(crimes.indexOf("Config.ChargeGroups")).matchAll(/^\s*\{ id = "(\w+)", label = "([^"]+)"/gm)].map(([, id, label]) => ({ id, label }));
const charges = [...crimes.matchAll(/^\s*\{ code = "\w+", group = "(\w+)", label = "([^"]+)", fine = (\d+), minutes = (\d+)/gm)].map(([, group, label, fine, minutes]) => ({
  label, group: groupIds.findIndex((entry) => entry.id === group) + 1, fine: Number(fine), minutes: Number(minutes),
}));
const prisons = [...jail.slice(jail.indexOf("Config.Prisons")).matchAll(/^ {8}label = "([^"]+)"/gm)].map(([, label], i) => ({ label, most: i ? 20 : 0, enable: true }));

export const config = {
  groups: groupIds.map((entry) => entry.label), charges, prisons, stars: has("none") ? {} : [1, 16, 23, 19, 18, 24, 4, 9, 25, 20], charge: { distance: 5, most: 5, fine: 1000000, change: { least: 50, most: 150 } },
  jail: { least: 5, most: 120, reason: 3, run: has("run") }, wanted: { days: [1, 3, 7, 30, 0], usual: 3, reason: 3, watch: true },
  locale, kinds, scale: Number(query.get("scale") ?? 1), results: [1, 2, 3, 4], ends: ["caught", "fined", "nobody", "false", "expired", "late", "script"], history: true, latest: 5, cards: true, officers: true, picture: false,
  muted: [4], hold: "Alt", most: 4, side: "right", top: 8, full: 6, card: { place: query.get("place") ?? "right", bottom: 6, photo: true },
};

const now = () => Math.floor(Date.now() / 1000);
const start = now();
const streets = ["Vespucci Boulevard", "Route 68", "Elgin Avenue", "Joshua Road", "Strawberry Avenue", "Alta Street", "Grove Street"];

const cases = has("none") ? [] : [
  { id: 1, n: 1, kind: 3, title: pick("Fuse box", "ลักตู้ไฟ"), street: streets[0], x: -700, y: -900, at: start - 42, till: start + 258, count: 1 },
  { id: 2, n: 2, kind: 2, title: has("long") ? pick("Robbery of the savings bank at the northern harbour", "ปล้นธนาคารออมทรัพย์สาขาท่าเรือฝั่งเหนือและร้านค้าข้างเคียง") : undefined, street: streets[1], x: 420, y: 2680, at: start - 118, till: start + 182, count: 3, by: has("long") ? LONG : "Marisa Quinn", phone: "081 552 0147", weapon: pick("Pool cue", "ไม้พูล"), note: has("long") ? pick("Two people in dark clothes, one of them went to the back entrance", "คนร้ายสองคนใส่ชุดดำ คนหนึ่งเดินอ้อมไปทางประตูหลัง") : undefined },
  { id: 3, n: 3, kind: 1, street: streets[2], x: 220, y: -320, at: start - 400, till: start + 1500, count: 1, crew: has("caller") ? [1] : [21], by: "Theo Lang", call: "police" },
  { id: 4, n: 4, kind: 4, title: pick("Shop break-in", "งัดร้านค้า"), street: streets[3], x: 1900, y: 3300, at: start - 700, till: start + 1200, count: 1, crew: [22, 23] },
];
const officers = [
  { id: 1, name: "Kit Arden" }, { id: 21, name: "Nora Vance", case: 3 }, { id: 22, name: has("long") ? LONG : "Joel Reyes", case: 4 }, { id: 23, name: "Mara Holt", case: 4 },
];
const moves = [1, -200, -1000, 20, 21, 700, 100, 330, 22, 1300, 2500, 200, 23, 1500, 2900, 80];

if (has("many")) {
  for (let i = 0; i < 56; i += 1) {
    cases.push({ id: 100 + i, n: 5 + i, kind: (i % 4) + 1, street: streets[i % 7], x: -1200 + ((i * 397) % 2600), y: i % 3 ? -2000 + ((i * 263) % 2200) : 1600 + ((i * 311) % 1900), at: start - i * 5, till: start + 300 - i * 5, count: 1 });
    if (i < 30) {
      officers.push({ id: 200 + i, name: `Officer ${i + 1}` });
      moves.push(200 + i, -1000 + ((i * 431) % 2500), -1800 + ((i * 287) % 5200), i * 40);
    }
  }
}
if (has("mine")) Object.assign(cases[1], { crew: [1, 21], till: start + 1500 });

const crews = [["Mara Holt"], ["Kit Arden"], ["Joel Reyes", "Nora Vance"], ["Nora Vance"], undefined];
const numbers = { "Mara Holt": 1, "Kit Arden": 2, "Joel Reyes": 3, "Nora Vance": 4 };
const results = [1, 3, 4, 2, 5];
const old = Array.from({ length: has("none") ? 0 : 130 }, (_, i) => ({
  id: 9000 - i, at: start - 900 - i * 2900, kind: (i % 4) + 1, title: i % 6 === 2 ? pick("Cable theft", "ลักสายไฟ") : undefined, street: streets[(i * 3) % 7], x: 0, y: 0, result: results[i % 5], crew: crews[i % 5],
  who: crews[i % 5]?.map((name) => numbers[name]),
}));

const DAY = 86400;
const near = has("none") ? [] : [
  { id: 31, name: has("long") ? LONG : "Dex Rowan", cuffed: true, times: 3 }, { id: 32, name: "Ivy Marsh", cuffed: true, wanted: 1, times: 6, owed: 57000 }, { id: 33, name: "Pim Hollis" },
  ...(has("many") ? Array.from({ length: 7 }, (_, i) => ({ id: 40 + i, name: `Suspect ${i + 1}`, cuffed: i % 2 === 0, wanted: i % 3 === 0 ? 2 : undefined, times: i })) : []),
];
const prisoners = has("none") ? [] : [
  { who: 1, id: 41, name: has("long") ? LONG : "Cole Harker", place: 1, charges: [1, 16, 24], left: 2280, total: 3000, since: start - 720, by: "Mara Holt" },
  { who: 2, id: 42, name: "Lena Frost", place: 2, charges: [4], left: 365, total: 900, since: start - 540, by: "Kit Arden" },
  { who: 3, id: 43, name: "Bram Osei", place: 1, charges: [19], left: 1320, total: 3600, since: start - 2280, by: has("long") ? LONG : "Joel Reyes" },
  { who: 4, id: 44, name: "Sia Quill", place: 2, charges: ["old_law"], left: 112, total: 300, since: start - 190 },
  { who: 5, name: "Owen Pike", place: 1, charges: [18], left: 1020, total: 1200, since: start - DAY, by: "Mara Holt" },
  ...(has("many") ? Array.from({ length: 70 }, (_, i) => ({ who: 60 + i, id: i % 3 ? 60 + i : undefined, name: `Prisoner ${i + 1}`, place: (i % 2) + 1, charges: [(i % 32) + 1, 3], left: 60 + i * 40, total: 3600, since: start - i * 300, by: "Kit Arden" })) : []),
];
const people = has("none") ? [] : [
  { who: 11, name: "Ivy Marsh", kind: 1, reason: pick("Bank robbery", "ปล้นธนาคาร"), till: start + 2 * DAY - 400 },
  { who: 12, id: 31, name: has("long") ? LONG : "Dex Rowan", kind: 2, reason: has("long") ? pick("Drove away from officers several times and was seen near the harbour", "ขับหนีหลายครั้ง และมีคนเห็นแถวท่าเรือฝั่งเหนือเมื่อคืน") : pick("Drove away several times", "ขับหนีหลายครั้ง") },
  { who: 13, name: "Otis Vane", kind: 1, reason: pick("Attacked an officer", "ทำร้ายตำรวจ"), till: start + 5 * DAY },
  { who: 14, name: "June Albright", kind: 2, reason: pick("False reports", "แจ้งเท็จบ่อย"), till: start + 5000 },
  { who: 15, id: 33, name: "Pim Hollis" }, { who: 16, name: "Owen Pike" },
  ...(has("many") ? Array.from({ length: 24 }, (_, i) => ({ who: 100 + i, name: `Citizen ${i + 1}` })) : []),
];
const papers = (who) => who === 15 ? [] : [
  { id: 900, kind: 1, at: start - 300, charges: [1, 16, 24], fine: 57000, minutes: 50, place: 1, owed: 57000, bill: 71, by: "Mara Holt" },
  { id: 890, kind: 3, at: start - 2 * DAY, charges: [], minutes: 4, by: "Kit Arden", note: pick("Helped with another case", "ช่วยให้ข้อมูลคดีอื่น") },
  { id: 880, kind: 1, at: start - 4 * DAY, charges: [23], fine: 2000, minutes: 10, place: 2, paid: 2000, bill: 60, by: "Kit Arden" },
  { id: 870, kind: 1, at: start - 7 * DAY, charges: [18], fine: 20000, minutes: 20, place: 1, paid: 12000, owed: 8000, bill: 51, by: has("long") ? LONG : "Joel Reyes" },
  { id: 860, kind: 1, at: start - 15 * DAY, charges: [25], fine: 8000, paid: 3000, by: "Nora Vance" },
  { id: 850, kind: 1, at: start - 20 * DAY, charges: [31], fine: 2000, bill: 40, by: "Nora Vance" },
  ...(has("many") ? Array.from({ length: 90 }, (_, i) => ({ id: 800 - i, kind: 1, at: start - (21 + i) * DAY, charges: [(i % 32) + 1], fine: 1000 * (i + 1), minutes: 10, place: 1, paid: 1000 * (i + 1), bill: 30, by: "Kit Arden" })) : []),
];

const card = {
  gang: { name: "Ivy Marsh", birth: "02/07/2001", sex: "f", height: 168, job: pick("Taxi driver", "คนขับแท็กซี่"), groups: [{ tag: "HBR", name: "Harbour", color: "#2f6fd0" }], logo: "data:image/svg+xml," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><path d="M50 4 96 30v40L50 96 4 70V30z" fill="#2f6fd0"/><path d="M50 22v54M30 52a20 22 0 0 0 40 0M38 34h24" stroke="#fff" stroke-width="9" fill="none"/></svg>') },
  tag: { name: "Cole Harker", birth: "1999-10-08", sex: "m", height: 181, job: pick("Mechanic", "ช่างยนต์"), groups: [{ tag: "HWK", name: "Harbour Hawks", color: "#ff8a3d" }] },
  both: { name: has("long") ? LONG : "Pim Hollis", birth: "19/01/1996", sex: "m", height: 176, job: has("long") ? pick("Senior mechanic of the northern workshop", "หัวหน้าช่างอาวุโสประจำอู่ซ่อมรถฝั่งเหนือ") : pick("Fisher", "ชาวประมง"), groups: [{ tag: "NLS", name: has("long") ? pick("The Neon Lotus Brotherhood of the East", "สมาคมดอกบัวนีออนแห่งฝั่งตะวันออก") : "Neon Lotus", color: "#d63ad0" }, { tag: "EMB", name: "Ember", color: "#ff7a3d" }] },
  none: { name: "Lena Frost", birth: "30/05/2003", sex: "f", height: 162, groups: [] },
};

export function play(take) {
  const send = (action, value) => take({ action, value });
  const change = (message) => send("board", { now: now(), ...message });
  const wait = has("slow") ? 1500 : 60;
  const me = officers[0];
  let watching = 0;
  const pages = {
    suspects: () => ({ rows: near }),
    charge: ({ targets }) => ({ done: targets.split(",").length }),
    prisoners: () => ({ rows: prisoners.map((row) => ({ ...row })) }),
    shorten({ who, minutes }) {
      const row = prisoners.find((entry) => entry.who === who);
      row.left = Math.max(0, row.left - minutes * 60);
      return { ok: true };
    },
    free({ who }) {
      prisoners.splice(prisoners.findIndex((entry) => entry.who === who), 1);
      return { ok: true };
    },
    people({ text = "", kind }) {
      const list = people.filter((row) => (!kind || row.kind === kind) && row.name.toLowerCase().includes(text.toLowerCase()));
      return { rows: list.slice(0, 30).map((row) => ({ ...row })), counts: [1, 2].map((one) => people.filter((row) => row.kind === one).length), more: list.length > 30 || has("many") };
    },
    person({ who, before }) {
      const all = papers(who);
      const list = before ? all.filter((row) => row.id < before) : all;
      const row = people.find((entry) => entry.who === who);
      const wanted = row.kind ? [{ kind: row.kind, reason: row.reason, at: start - 6 * DAY, by: "Nora Vance", till: row.till }] : [];
      return {
        rows: list.slice(0, 40), more: list.length > 40, person: { name: row.name, birth: "14/03/1998", sex: "m", job: pick("Mechanic", "ช่างยนต์"), phone: "081 552 0156", left: who === 16 ? 1020 : undefined }, wanted,
        totals: { times: all.filter((entry) => entry.kind === 1).length, jailed: all.length ? 3 : 0, fines: all.length ? 87000 : 0, owed: all.length ? 65000 : 0 },
      };
    },
    warrant({ who, kind, reason, days }) {
      Object.assign(people.find((row) => row.who === who), { kind, reason, till: config.wanted.days[days - 1] ? now() + config.wanted.days[days - 1] * DAY : undefined });
      return { ok: true };
    },
    lift({ who }) {
      Object.assign(people.find((row) => row.who === who), { kind: undefined, reason: undefined, till: undefined });
      return { ok: true };
    },
  };
  useMock({
    near(on) {
      clearTimeout(watching);
      if (on) watching = setTimeout(() => send("near", near.map((row) => row.id).join(",")), 30);
    },
    async page(name, options) {
      await new Promise((done) => setTimeout(done, wait));
      if (has("broken")) return null;
      if (name !== "history") return pages[name](options);
      const { kind, mine, who, ended } = options;
      const officer = mine ? "Kit Arden" : Object.keys(numbers).find((key) => numbers[key] === who);
      const list = old.filter((row) => (!kind || row.kind === kind) && (!officer || row.crew?.includes(officer)) && (!ended || row.at < ended));
      return { rows: list.slice(0, 40), more: list.length > 40 };
    },
    op(name, id, result) {
      const entry = cases.find((row) => (id ? row.id === id : row.crew?.includes(1)));
      setTimeout(() => {
        if (name === "take") Object.assign(entry, { crew: [...(entry.crew ?? []), 1], till: now() + 1800 });
        if (name === "leave") Object.assign(entry, { crew: entry.crew.filter((other) => other !== 1) });
        me.case = name === "take" ? entry.id : undefined;
        if (name === "finish") {
          cases.splice(cases.indexOf(entry), 1);
          old.unshift({ ...entry, id: 9999, at: now(), result, crew: ["Kit Arden"], who: [2] });
          change({ over: [entry.id], officers: [{ ...me }], latest: old.slice(0, 5) });
        } else change({ cases: [{ ...entry }], officers: [{ ...me }] });
      }, 60);
    },
  });
  const full = () => ({ full: true, now: now(), cases, officers, moves, latest: old.slice(0, 5), me: {
    id: 1, board: true, take: true, history: !has("low"), charge: true, change: !has("low"), case: true, jail: true, prisoners: true, release: !has("low"), records: true, wanted: !has("low"),
  } });
  const screen = query.get("screen") ?? "board";
  desk.view = query.get("view") ?? "board";
  window.mock = { send, open: () => send("board", full()), close: () => send("board", false) };
  if (screen === "board") setTimeout(() => window.mock.open(), 80);
  if (screen === "jail") send("jail", { place: has("long") ? LONG : prisons[0].label, left: 2292, total: 3000, charges: has("none") ? {} : [1, 16, 24] });
  if (screen === "chase") send("count", { what: "chase", seconds: 10 });
  if (screen === "curfew") send("count", { what: "curfew", seconds: 15 });
  if (screen === "card") send("card", card[query.get("card") ?? "gang"]);
  if (screen === "alerts") {
    const shown = has("many") ? cases.slice(0, 5) : cases.slice(0, 2);
    shown.forEach((entry, i) => send("alert", { ...entry, meters: 640 + i * 2780, ms: 20000 }));
    if (has("holding")) send("holding", true);
    if (has("taken")) setTimeout(() => send("alertTaken", { id: 2, name: "Nora Vance" }), 500);
  }
}
