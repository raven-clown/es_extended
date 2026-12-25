import source from "@locale?raw";
import * as desk from "./desk.mock.js";
import { desk as state, useMock } from "./desk.svelte.js";

// Only for `npm run dev`. ?screen=line|ring|battle, and called, near=<meters>, nomedic, nogang, wait, noexpire, nolives, ready, many, long, long time as left=<seconds>, back=<seconds> to the respawn, late=<ms> until the team arrives

const at = source.indexOf("Config.Locale.ui");
const locale = Object.fromEntries([...source.slice(at).matchAll(/^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([, key, text]) => [key, text]));

const thai = /[ก-๛]/.test(locale.call);
const pick = (en, th) => (thai ? th : en);
const LONG = pick("Maximiliana Featherstonehaugh-Montgomery", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");
const query = new URLSearchParams(location.search);
const has = (name) => query.has(name);
const value = (name, usual) => Number(query.get(name) ?? usual);

export const config = { locale, currency: "$", scale: value("scale", 1), line: 1500, giveup: 3000, window: desk.setup(query, pick, has("nozones")), keys: { take: "E", pass: "Q", more: "H" } };

const keys = { call: "G", gang: "Y", move: "X", leave: "T", respawn: "E", vote: "F", back: "A", next: "D" };
const action = (kind, key, more) => ({ kind, key, wait: 0, hold: 0, on: true, fee: 0, ...more });
const long = has("long");

const base = {
  keys, left: value("left", 1906), since: has("wait") ? 40 : 794, called: has("called") || has("near"), medics: has("nomedic") ? false : 3, members: has("nogang") ? 0 : 11,
  call: has("called") || has("near") ? 112 : 0, ring: 0, giveup: has("wait") ? 140 : 0, move: true, canCall: true, moveIn: 0, watch: false,
};
if (has("noexpire")) base.left = false;

const views = {
  line: () => ({ ...base, style: "line" }),
  ring: () => ({
    ...base, style: "ring", since: 4, left: false, move: false, giveup: false, members: 0,
    mode: {
      label: long ? pick("The great airdrop of the northern harbour and all its islands", "ศึกชิงกล่องเสบียงกลางอ่าวท่าเรือฝั่งเหนือและหมู่เกาะรอบนอกทั้งหมด") : "Airdrop",
      style: "ring", ends: 200, lives: has("nolives") ? 0 : 2, watch: false, team: true, call: has("many"),
      actions: [
        action("respawn", "respawn", { wait: has("ready") ? 0 : value("back", 10), note: long ? pick("At the meeting point of your team", "จุดรวมพลของทีม") : "" }),
        action("help", has("many") ? "vote" : "call"),
        action("leave", "leave", { hold: 3 }),
        ...(has("many") ? [action("custom", "gang", { label: pick("Drop your bag", "ทิ้งกระเป๋า"), note: "", count: [1, 3] })] : []),
      ],
    },
  }),
  battle: () => ({
    ...base, style: "battle", since: 4, left: false, move: false, giveup: false, members: 0, watch: true, killer: long ? LONG : "Aruni Page", weapon: pick("Knuckle duster", "ไม้พูล"), health: 34,
    mode: {
      label: "Battle", style: "battle", ends: 200, lives: 2, watch: true, team: true, call: false,
      actions: [
        action("help", "respawn", { label: pick("Ask for a revive", "ขอชุบ") }),
        action("custom", "vote", { label: pick("Give up the round", "ยอมแพ้รอบ"), count: [1, 3] }),
        action("leave", "leave", { hold: 3, label: pick("Leave the match", "ออกจากแมตช์") }),
      ],
    },
  }),
};

export function play(take) {
  const name = query.get("screen") ?? "line";
  const show = (more) => take({ action: "show", view: { ...views[name](), ...more } });
  window.mock = { take, show };
  if (name === "desk") {
    if (has("tab")) state.tab = query.get("tab");
    const board = desk.desk(query, pick, take, LONG);
    useMock(board);
    window.mock.board = board;
    return;
  }
  if (has("closed")) return;
  show();
  if (has("line")) take({ action: "line", value: { place: { kind: "place", a: 2 }, coming: { kind: "coming", a: long ? LONG : "Rosa Imani", b: 640 }, away: { kind: "coming", a: "Rosa Imani", b: false }, again: { kind: "again" } }[query.get("line")] });
  if (has("near")) take({ action: "near", value: value("near", 640) });
  const late = value("late", 0);
  if (name !== "line") setTimeout(take, late, { action: "team", value: { alive: 4, all: 5, meters: name === "ring" ? 26 : 18 } });
  if (name === "battle") take({ action: "watch", value: long ? LONG : "Ivy Marsh" });
}
