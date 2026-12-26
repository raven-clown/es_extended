import board from "@board?raw";
import source from "@locale?raw";
import { useMock } from "./desk.svelte.js";

// Only for `npm run dev`. ?screen=board|alerts|card, and none, many, long, low (a rank without the history), slow, broken, card=gang|tag|both|none|photo, mine, taken

const pairs = (text) => Object.fromEntries([...text.matchAll(/^\s*(?:\["(\w+)"\]|(\w+))\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([, quoted, key, value]) => [quoted ?? key, value]));
const locale = pairs(source.slice(source.indexOf("ui = {")));
const kinds = [...board.slice(board.indexOf("Config.Kinds")).matchAll(/^\s*\{ id = "\w+", label = "([^"]+)"/gm)].map(([, label]) => label);

const thai = /[ก-๛]/.test(locale.title);
const pick = (en, th) => (thai ? th : en);
const LONG = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");
const query = new URLSearchParams(location.search);
const has = (name) => query.has(name);

export const config = {
  locale, kinds, scale: Number(query.get("scale") ?? 1), results: [1, 2, 3, 4], ends: ["caught", "fined", "nobody", "false", "expired", "late", "script"], history: true, latest: 5, cards: true, officers: true, picture: false,
  muted: [4], hold: "Alt", most: 4, side: "right", top: 8, full: 6, card: { place: query.get("place") ?? "right", bottom: 6, photo: true },
};

const now = () => Math.floor(Date.now() / 1000);
const start = now();
const streets = ["Vespucci Boulevard", "Route 68", "Elgin Avenue", "Joshua Road", "Strawberry Avenue", "Alta Street", "Grove Street"];

const cases = has("none") ? [] : [
  { id: 1, n: 1, kind: 3, title: pick("Fuse box", "ลักตู้ไฟ"), street: streets[0], x: -700, y: -900, at: start - 42, till: start + 258, count: 1 },
  { id: 2, n: 2, kind: 2, title: has("long") ? pick("Robbery of the savings bank at the northern harbour", "ปล้นธนาคารออมทรัพย์สาขาท่าเรือฝั่งเหนือและร้านค้าข้างเคียง") : undefined, street: streets[1], x: 420, y: 2680, at: start - 118, till: start + 182, count: 3, by: has("long") ? LONG : "Marisa Quinn", phone: "081 552 0147", weapon: pick("Pool cue", "ไม้พูล"), note: has("long") ? pick("Two people in dark clothes, one of them went to the back entrance", "คนร้ายสองคนใส่ชุดดำ คนหนึ่งเดินอ้อมไปทางประตูหลัง") : undefined },
  { id: 3, n: 3, kind: 1, street: streets[2], x: 220, y: -320, at: start - 400, till: start + 1500, count: 1, crew: [21], by: "Theo Lang" },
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
  useMock({
    async page(_, { kind, mine, who, ended }) {
      await new Promise((done) => setTimeout(done, wait));
      if (has("broken")) return null;
      const name = mine ? "Kit Arden" : Object.keys(numbers).find((key) => numbers[key] === who);
      const list = old.filter((row) => (!kind || row.kind === kind) && (!name || row.crew?.includes(name)) && (!ended || row.at < ended));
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
  const full = () => ({ full: true, now: now(), cases, officers, moves, latest: old.slice(0, 5), me: [1, true, !has("low")] });
  const screen = query.get("screen") ?? "board";
  window.mock = { send, open: () => send("board", full()), close: () => send("board", false) };
  if (screen === "board") setTimeout(() => window.mock.open(), 80);
  if (screen === "card") send("card", card[query.get("card") ?? "gang"]);
  if (screen === "alerts") {
    const shown = has("many") ? cases.slice(0, 5) : cases.slice(0, 2);
    shown.forEach((entry, i) => send("alert", { ...entry, meters: 640 + i * 2780, ms: 20000 }));
    if (has("holding")) send("holding", true);
    if (has("taken")) setTimeout(() => send("alertTaken", { id: 2, name: "Nora Vance" }), 500);
  }
}
