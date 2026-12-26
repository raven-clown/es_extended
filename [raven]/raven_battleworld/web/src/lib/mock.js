import source from "@locale?raw";
import { app, here } from "./store.svelte.js";
import { book } from "./books.svelte.js";
import { desk, to, toChallenge, toPerson } from "./desk.svelte.js";
import { HOW, PHASE } from "./match.js";
import { library, moment } from "./mock.books.js";

// Only for `npm run dev`.
// ?screen=base|round|fight|field|win|lose|draw|final|winner|victory|summary with size=<people a side>, side=2, look=slant, long, nologo, table, ring, back=<deg>, hurt,
// hand, banned, lying, saving, paused, resume, last, buffs, feed, drawn, lost, walkover, at=<ms of the scene>, left=<seconds>
// ?window=rooms|create|limits|lobby with council, inside, none, many, long, nogang, running, count, view of the lobby by size=<people>
// ?window=ranking|history|person with part=gangs|players|weapons, lens=overview|weapons|matches, who=<number>, empty, few, new, extra, guns, fixed, walkover, wait=<ms>, silent
// ?window=rooms&leader with duels is a leader of a gang, ?window=create&leader&challenge the page for one
// ?ask shows the card that calls somebody, ?report the one for the council
// ?screen=<any of them>&stands is a match watched from outside with pick=<place>
// ?screen=fight&watch is council mode with pick=<place>, taken, noreports. ?screen=fight&chat=side|council opens the chat with head, stuck, by, nobody

const section = (name) => source.slice(source.indexOf(name));
const pairs = (text) => Object.fromEntries([...text.matchAll(/^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([, key, value]) => [key, value]));
const ui = section("ui = {");
const locale = pairs(ui.slice(0, ui.indexOf("\n    },")));
const thai = /[ก-๛]/.test(locale.create);
const pick = (en, th) => (thai ? th : en);

const query = new URLSearchParams(location.search);
const has = (name) => query.has(name);
const value = (name, usual) => Number(query.get(name) ?? usual);
const long = has("long");

const svg = (body) => `data:image/svg+xml;charset=utf-8,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">${body}</svg>`)}`;
const HARBOUR = svg(
  `<defs><linearGradient id="a" x2="0" y2="1"><stop stop-color="#fff"/><stop offset="1" stop-color="#a9c9e4"/></linearGradient><linearGradient id="b" x2="0" y2="1"><stop stop-color="#27c0ff"/><stop offset="1" stop-color="#0b6fb4"/></linearGradient></defs><g fill="#051526" stroke="#051526" stroke-width="30" stroke-linejoin="round"><circle cx="256" cy="74" r="44"/><path d="M160 134H352V174H160zM256 494C146 478 66 402 50 286L36 306 66 214 142 278 112 276C130 344 176 392 236 404V120H276V404C336 392 382 344 400 276L370 278 446 214 476 306 462 286C446 402 366 478 256 494ZM22 212H490L462 262 490 312H22L50 262Z"/></g><circle cx="256" cy="74" r="32" fill="none" stroke="url(#a)" stroke-width="22"/><path d="M160 134H352V174H160zM256 494C146 478 66 402 50 286L36 306 66 214 142 278 112 276C130 344 176 392 236 404V120H276V404C336 392 382 344 400 276L370 278 446 214 476 306 462 286C446 402 366 478 256 494Z" fill="url(#a)"/><path d="M22 212H490L462 262 490 312H22L50 262Z" fill="url(#b)"/><text x="256" y="286" text-anchor="middle" font-family="Impact" font-size="70" letter-spacing="5" fill="#fff">HARBOUR</text>`,
);
const EMBER = svg(
  `<defs><radialGradient id="a" cx=".5" cy=".46" r=".62"><stop stop-color="#7c2a0a"/><stop offset=".6" stop-color="#2b0f07"/><stop offset="1" stop-color="#0d0605"/></radialGradient><linearGradient id="b" x2="0" y2="1"><stop stop-color="#ffd257"/><stop offset=".5" stop-color="#ff7a1f"/><stop offset="1" stop-color="#c31f10"/></linearGradient></defs><circle cx="256" cy="246" r="214" fill="url(#a)" stroke="#c9b8a4" stroke-width="16"/><path d="M262 52C300 122 380 164 380 268 380 346 326 392 256 392 186 392 132 344 132 272 132 216 166 186 180 138 204 166 212 188 212 210 242 172 262 122 262 52Z" fill="url(#b)" stroke="#120807" stroke-width="9"/><path d="M260 226C290 266 316 286 316 326 316 360 290 380 256 380 222 380 198 358 198 328 198 296 230 274 260 226Z" fill="#fff0b8"/><text x="256" y="474" text-anchor="middle" font-family="Impact" font-size="84" letter-spacing="6" fill="#ffd9a0" stroke="#120807" stroke-width="10" paint-order="stroke">EMBER</text>`,
);

const LONG = pick("Maximiliana Featherstonehaugh", "เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล");
const logo = (picture) => (has("nologo") ? undefined : picture);
const gang = (id, name, tag, color, picture, online) => ({ id, name, tag, color, logo: logo(picture), online });
const GANGS = [
  gang(1, long ? pick("Brotherhood of the Northern Harbour", "พี่น้องแห่งท่าเรือฝั่งเหนือสุดขอบฟ้า") : "Harbour", "HBR", "#2f9fe0", HARBOUR, 14),
  gang(2, long ? pick("Everlasting Embers of the Old Town", "ถ่านไฟเก่าแห่งย่านเมืองเก่าชั่วนิรันดร์") : "Ember", "EMB", "#d98a35", EMBER, 11),
  gang(3, "Velvet Row", "VLV", "#a24fd0", undefined, 9), gang(4, "Northside", "NS", "#3cb878", undefined, 6), gang(5, "Kestrel", "KST", "#d8485a", undefined, 21), gang(6, "Old Mill", "MILL", "#d7c13a", undefined, 3), gang(7, "Tide", "T", "#39c2c9", undefined, 0),
];

const NAMES = [
  "Navin Sax", "Ivy Marsh", "Tom Hale", "Pim Suda", "Ken Osei", "Lena Ford", "Rafa Cruz", "Mali Wong", "Otto Berg", "June Park", "Sami Noor", "Vera Lund", "Dan Kole", "Fah Prim", "Gus Penn", "Nell Shaw", "Arun Dee", "Zoe Lane", "Hugo Reis", "Mint Kaew",
  "Paul Voss", "Rin Aoki", "Bo Ek", "Cara Dunn", "Leo Tran", "Ploy Sri", "Ned Frost", "Una Bell", "Ivan Petrov", "Dao Nim", "Aruni Page", "Cole Reed", "Mek Thong", "Sia Moon", "Jay Holt", "Tess Orr", "Win Chai", "Abel Cruz", "Nina Falk", "Ruben Diaz", "Som Oh", "Eva Stone",
  "Kit Lowe", "Yui Tan", "Max Bauer", "Fon Lada", "Ali Shah", "Bea Knox", "Tar Boon", "Ines Costa", "Milo Finch", "Gift Orn", "Sven Dahl", "Kai Mori", "Rosa Imani", "Beam Nat", "Ezra Hill", "Joy Lim", "Noah Quist", "Ann Vela",
];
const nameOf = (i) => (long && i % 3 === 0 ? LONG : NAMES[i % NAMES.length]);

const range = (usual, least, most, step = 1) => ({ usual, least, most, step });
const weapon = (name, label, most = -1, more = {}) => ({ name, label, kind: 1, most, ...more });
const weapons = [
  weapon("WEAPON_WRENCH", "Wrench", 3), weapon("WEAPON_POOLCUE", "Pool cue", 5), weapon("WEAPON_BAT", "Bat", 5), weapon("WEAPON_MACHETE", "Machete", 2), weapon("WEAPON_HATCHET", "Hatchet", 1), weapon("WEAPON_KNIFE", "Knife"), weapon("WEAPON_SWITCHBLADE", "Switchblade"),
  weapon("WEAPON_GOLFCLUB", "Golf club", 0), weapon("WEAPON_BATTLEAXE", "Battle axe", 1), weapon("WEAPON_CROWBAR", "Crowbar"), weapon("WEAPON_HAMMER", "Hammer"), weapon("WEAPON_KNUCKLE", "Knuckle duster"), weapon("WEAPON_BOTTLE", "Bottle"), weapon("WEAPON_DAGGER", "Dagger"),
  weapon("WEAPON_PISTOL", "Pistol", -1, { kind: 2 }), weapon("WEAPON_ASSAULTRIFLE", "Assault rifle", 5, { kind: 2 }), weapon("WEAPON_PUMPSHOTGUN", "Pump shotgun", 3, { kind: 2 }), weapon("WEAPON_POOLCUE_LV2", "Pool cue, gold", 5, { main: 2, hidden: true }),
].map((entry, i) => ({ main: i + 1, ...entry }));
const arena = (name, x, y, radius, base, a, b) => ({ name, x, y, radius, base, bases: [{ x: a[0], y: a[1] }, { x: b[0], y: b[1] }] });
const worth = { win: 3, draw: 1, lose: 0 };
const names = pairs(section("arenas = {").split("\n    },")[0]);
const kitNames = pairs(section("kits = {").split("\n    },")[0]);
const buffNames = pairs(section("buffs = {").split("\n    },")[0]);

const on = Object.fromEntries(["gangs", "citizens", "open", "password", "call", "rates", "council", "locker", "revive", "friendly", "surrender", "ring", "back", "substitutes", "ready", "table", "feed", "buffs", "round", "result", "winner", "victory", "summary", "points", "story", "mvp", "awards", "watch", "correct", "chat", "reports", "unstuck", "agree", "lock", "history", "results", "ranking", "stats", "play", "kits", "schedule", "spectate"].map((name) => [name, true]));
for (const name of (query.get("off") ?? "").split(",")) if (name) on[name] = false;

export const config = {
  locale, scale: value("scale", 1), look: query.get("look") ?? "theme", choice: !has("nochoice"), features: { ...on, bar: { faces: true }, lock: on.lock && { sets: true }, ranking: on.ranking && { gangs: true, players: true, weapons: true } }, weapons,
  memory: { period: "month", sort: "points" },
  arenas: [
    arena(names.airport, -1336, -3044, 45, 7, [-1378, -3044], [-1294, -3044]), arena(names.airplane, 2400, 3085, 38, 6, [2400, 3120], [2400, 3050]), arena(names.soldier, -2138, 3248, 45, 7, [-2168, 3277], [-2108, 3219]),
    arena(names.prison, 1690, 2530, 36, 6, [1666, 2553], [1714, 2507]), arena(names.braddock, 2310, 4885, 45, 7, [2280, 4857], [2340, 4913]),
  ],
  buffs: ["health", "power", "shield", "speed"].map((name) => ({ name: buffNames[name], icon: name })), kits: has("nokits") ? [] : [{ name: kitNames.street, weapons: [3, 12], armour: false }, { name: kitNames.blades, weapons: [14, 9], armour: false }, { name: kitNames.pistols, weapons: [15, 6], armour: 50 }, ...(has("manykits") ? Array.from({ length: 5 }, (_, i) => ({ name: `${kitNames.street} ${i + 2}`, weapons: [3, 4, 9, 12], armour: 100 })) : [])].map((kit) => ({ ...kit, weapons: kit.weapons.filter((code) => weapons[code - 1]) })), awards: ["medic", "damage", "opener", "survivor"], pictures: "", extension: "png", fists: "Fists",
  room: { size: range(5, 1, 30), need: range(3, 1, 10), time: range(300, 60, 900, 30), revives: range(1, 0, 5), sizes: [5, 10, 15, 20, 25, 30], weapons: 1, locker: 4, auto: true, call: true, friendly: false, spectate: true },
  breaks: { field: 60, base: 60, final: 60, limits: range(60, 0, 300, 15) }, points: { on: true, change: true, most: 20, modes: [worth, worth, worth] }, lock: { tell: true, free: true }, story: "match",
  finale: { winner: 5.2, victory: 7, most: 5 }, resume: 3, intro: 4, result: 3, revive: 5, colors: ["#0aaffb", "#f0924a"], bar: { top: 16, scale: 1, hurry: 10 }, feed: { side: "right", top: 112, edge: 30, scale: 1, rows: 4, seconds: has("feed") ? 9999 : 6 }, buffBar: { bottom: 44, scale: 1 },
  actions: { join: 1, leave: 2, look: 3, ready: 4, base: 5, stop: 6, go: 7, cancel: 8, pause: 9, resume: 10, locker: 11, revive: 12, let: 13, table: 14, gangs: 15, lock: 16, dropset: 17, story: 18, watch: 19, unwatch: 20, claim: 21, done: 22, deaf: 23, stuck: 24, agree: 25, plans: 26, unplan: 27, sit: 28, rise: 29, accept: 30, decline: 31, withdraw: 32 }, keys: { table: "TAB", join: "Y", base: "G", ready: "F5", use: "E", gang: "G", chat: "U" },
  schedule: { days: 14, note: 40 }, challenge: { rank: has("ranked"), story: has("ranked") },
  reports: { length: 160, shown: has("chat") ? 9999 : 10, pause: 120 }, correct: { step: 30, most: 600 }, to: { side: 1, council: 2 }, logs: { pause: 2, resume: 3, cancel: 4, raise: 8, spawn: 9, arm: 10, remove: 11, swap: 12, bring: 13, time: 14, score: 15, replay: 16, limits: 17, amend: 18 },
};

const size = value("size", 5);
const side = value("side", 1);
const people = () => Array.from({ length: size * 2 }, (_, i) => ({ place: i + 1, id: 20 + i, side: i % 2 ? 2 : 1, name: nameOf(i % 2 ? 30 + (i - 1) / 2 : i / 2), out: false, gone: false, rate: 40 + ((i * 7) % 45) }));

const PHASES = { base: PHASE.base, round: PHASE.intro, fight: PHASE.fight, field: PHASE.field, win: PHASE.result, lose: PHASE.result, draw: PHASE.result };

function phase(name, more) {
  const last = { win: side, lose: 3 - side, draw: 0 }[name];
  const seconds = value("left", { base: 48, round: 4, fight: 137, field: 48, final: 52 }[name] ?? 3);
  return { phase: PHASES[name] ?? PHASE.final, left: seconds * 1000, round: name === "base" && !has("later") ? 1 : 3, a: 1 + (last === 1), b: 1 + (last === 2), paused: has("resume") ? 2 : has("paused") ? 1 : 0, resume: 2600, took: 102, deciding: has("last"), last, how: value("how", last === 0 ? HOW.draw : HOW.out), winner: null, walkover: false, ...more };
}

function finalOf() {
  const winner = has("drawn") ? 0 : has("lost") ? 3 - side : side;
  const awards = [[3, 2], [4, 1], [5, 4]];
  const rows = people().map((row, i) => {
    const place = Math.floor(i / 2);
    const mine = row.side === (winner || 1);
    const kills = Math.max(0, (mine ? 7 : 5) - (place % 7));
    const given = mine ? awards[place - 1] : i === (winner === 1 ? 3 : 2) ? [3, 3] : null;
    return { place: row.place, id: row.id, side: row.side, name: row.name, kills, deaths: 1 + ((i * 3) % 4), assists: (i * 5) % 6, revives: i % 3, damage: 1240 - place * 37, arms: [1 + (i % 6), 1 + ((i + 3) % 11)], mvp: mine && place === 0, award: given?.[1], value: given ? [4, 1890, 3, 1][given[1] - 1] : undefined, points: mine ? 3 : 0, gone: i === 7 };
  });
  return {
    winner, walkover: has("walkover"), a: winner === 0 ? 2 : winner === 1 ? 3 : 1, b: winner === 0 ? 2 : winner === 2 ? 3 : 1, people: rows, rounds: [[1, 1, 141], [2, 1, 96], [1, 2, 300], [winner || 2, 1, 57]], ranked: !has("friendlymatch"),
    story: has("nostory") ? undefined : { name: long ? pick("The long war of the northern docks", "ศึกชิงท่าเรือฝั่งเหนืออันยาวนาน") : pick("Dock war", "ศึกท่าเรือ"), a: 5, b: 4, plusA: winner === 1 ? 1 : 0, plusB: winner === 2 ? 1 : 0 }, seconds: 60, play: has("play") ? 12.8 : undefined,
  };
}

// Stands for the characters of the game, they are not part of the page
function figures(count) {
  const layer = document.createElement("div");
  layer.style.cssText = "position:fixed;inset:0;z-index:-1";
  const spots = [0.5, 0.33, 0.67, 0.17, 0.83].slice(0, count);
  layer.innerHTML = spots.map((x, i) => `<svg viewBox="0 0 120 300" style="position:absolute;left:${x * 100}%;bottom:14%;height:${i ? 58 : 66}%;transform:translateX(-50%)"><defs><linearGradient id="f${i}" x2="0" y2="1"><stop stop-color="#8b98aa"/><stop offset="1" stop-color="#333c49"/></linearGradient></defs><path fill="url(#f${i})" d="M60 6c13 0 20 10 20 23s-8 25-20 25-20-12-20-25S47 6 60 6zM30 62c10-5 50-5 60 0 10 6 14 16 15 28l5 62-14 2-9-52v58l3 134H64l-4-112-4 112H30l3-134v-58l-9 52-14-2 5-62c1-12 5-22 15-28z"/></svg>`).join("");
  document.body.prepend(layer);
}

function playMatch(take, skip) {
  const name = query.get("screen");
  const send = (action, data) => take({ action, value: data });
  const ended = ["final", "winner", "victory", "play", "summary"].includes(name);
  send("enter", {
    watched: has("watch"), stands: has("stands"), code: "K7QF2", place: has("watch") || has("stands") ? 0 : side === 2 ? 2 : 1, side, arena: 1, size, need: 3, time: 300, locker: 4, revives: 1, weapons: 1, limits: weapons.map((entry) => entry.most), friendly: false, a: GANGS[0], b: GANGS[1], people: people(), phase: phase(ended ? "fight" : name, name in PHASES && PHASES[name] === PHASE.result ? { phase: PHASE.fight, a: 1, b: 1 } : {}),
  });
  if (has("at")) app.moment = value("at", 0);

  const live = people().map((row) => [row.place, row.place === 1 ? 82 : Math.max(8, 100 - ((row.place * 23) % 90)), (row.place * 35) % 100]).filter(([place]) => has("watch") || has("stands") || (place % 2 ? 1 : 2) === side);
  if (name !== "base" && name !== "round") {
    send("live", live);
    send("stats", people().map((row, i) => ({ place: row.place, kills: 5 - (((i >> 1) * 2 + (i % 2)) % 6), deaths: (i >> 1) % 4, assists: (i * 2) % 5, revives: (i * 3) % 4 >> 1, damage: Math.round(940 / (1 + (i >> 1) * 0.4)), arms: [[1, 2], [4], [3, 6], [], [1], [5, 9]][(i * 5) % 6] })));
  }
  if (name === "fight" || PHASES[name] === PHASE.result) {
    const own = side === 1 ? 1 : 2;
    send("kill", { killer: 8, victim: 5, weapon: 4, ring: false, head: false });
    send("kill", { killer: own, victim: own === 1 ? 4 : 3, weapon: 2, ring: false, head: false });
    if (size > 5) for (let i = 11; i < size * 1.4; i += 3) send("kill", { killer: 6, victim: i, weapon: 0, ring: false, head: false });
    send("kill", { killer: 0, victim: 9, weapon: 0, ring: true, head: false });
    send("kill", { killer: 3, victim: 10, weapon: 15, ring: false, head: true });
  }
  if (name === "fight" || has("buffs")) [[1, 4, 14], [1, 3, 6], [3, 1, 18], [7, 2, 9], [2, 4, 14], [4, 3, 12]].forEach(([place, buff, seconds]) => send("buff", { place, buff, seconds: has("buffs") ? seconds * 20 : seconds }));
  if (PHASES[name] === PHASE.result) send("phase", phase(name));
  if (name === "base") send("prompts", [{ key: "use", what: "own", label: "E", name: long ? LONG : nameOf(0) }, { key: "gang", what: "gang", label: "G", name: GANGS[side - 1].name }]);
  if (name === "field") send("prompts", [{ key: "base", what: "base", label: "G" }]);
  if (name === "field" || name === "base") send("ready", [2, 5, 1, 5]);
  if (has("ring") || has("hurt")) {
    send("ring", { wait: has("hurt") ? 0.01 : 7.5 });
    send("back", { far: 12, turn: value("back", 40) });
  }
  if (has("hand") || has("banned")) {
    const show = () => send("hand", { code: 2, reason: has("banned") ? 2 : 1, limit: 5, label: "Pool cue" });
    show();
    setInterval(show, 4000);
  }
  if (has("lying")) send("lying", { place: 5, key: "E" });
  if (has("saving")) send("saving", { place: 5, seconds: 5 });
  if (has("table")) send("table", true);
  if (has("watch")) playWatch(send);
  if (has("stands")) {
    send("seat", { delay: 30 });
    playSeen(send);
  }
  if (has("chat")) playChat(send);
  if (ended) {
    send("phase", phase("final"));
    if (name === "victory" || name === "final") figures(size);
    send("final", finalOf());
    if (has("play")) send("play", moment(1, [2, 6, 3, 4, 8].slice(0, value("deeds", 3)), 3));
    if (name === "play") figures(3);
    const steps = { victory: 1, play: 2, summary: has("stands") ? 1 : 2 + has("play") }[name] ?? 0;
    for (let i = 0; i < steps && !has("walkover"); i += 1) skip();
    if (name === "play" && !has("late")) setTimeout(() => send("playing"), 300);
  }
  window.addEventListener("keydown", (e) => {
    if (e.key === "Tab") (e.preventDefault(), send("table", true));
    if (e.key === " ") skip();
  });
  window.addEventListener("keyup", (e) => e.key === "Tab" && send("table", false));
  Object.assign(window.mock, { send, phase, finalOf });
}

function planned() {
  const open = (n) => ({ id: 0, name: pick(`Side ${n}`, `ฝั่ง ${n}`), tag: String(n) });
  const none = { id: 0, name: section("side_citizens").match(/"([^"]*)"/)[1], tag: "?" };
  const row = (id, day, minute, left, a, b, more) => ({ id, day, minute, left, mode: a.id ? (b.id ? 1 : 2) : 3, arena: 1, size: 5, a, b, ...more });
  const rows = [
    row(1, 20261225, 1290, 2880, GANGS[0], GANGS[1], { story: pick("Dock war", "ศึกท่าเรือ"), win: 3 }), row(2, 20261225, 1335, 5580, GANGS[2], GANGS[3], { arena: 4, size: 10, win: 5, note: long ? LONG : undefined }),
    row(0, 20261226, 1200, 83880, open(1), open(2), { arena: 5, size: 3, every: 1 }), row(3, 20261226, 1260, 87480, GANGS[4], none, { arena: 2, win: 3 }), row(4, 20261227, 1260, 173880, GANGS[0], GANGS[2], { arena: 3, size: 15, win: 10, note: pick("Match of the month", "คู่ใหญ่ประจำเดือน") }),
  ];
  if (has("soon")) Object.assign(rows[0], { code: "K7QF2", left: 400 });
  if (has("many")) for (let i = 0; i < 24; i += 1) rows.push(row(10 + i, 20261228 + (i >> 3), 600 + (i % 8) * 90, 200000 + i * 5000, GANGS[i % 7], GANGS[(i + 3) % 7], { arena: 1 + (i % 5), size: 5 + (i % 4) * 5, win: 3 }));
  return has("none") ? [] : rows;
}

const CRIES = [
  pick("I fell through the floor next to the plane, I can not get up", "ตกลงไปใต้พื้นข้างเครื่องบิน ขึ้นมาไม่ได้"), pick("My bat is gone since I came back", "กลับเข้ามาแล้วไม้เบสบอลหาย"), pick("Two of them hit me while I was still loading", "โดนรุมตอนยังโหลดไม่เสร็จ"),
];

function playSeen(send) {
  const many = people();
  send("hands", many.map((row, i) => [row.place, [2, 4, 3, 5, 0, 6][i % 6]]));
  send("names", many.flatMap((row, i) => (row.place > 10 ? [] : [row.place, 330 + ((i * 217) % 380), 380 + ((i * 131) % 300), 1000 - ((i * 40) % 180)])));
  if (has("gone")) send("people", [{ ...many[2], gone: true }]);
  if (value("pick", 0)) send("follow", value("pick", 0));
}

function playWatch(send) {
  const many = people();
  playSeen(send);
  const cry = (id, i, more) => ({ id, code: "K7QF2", place: many[i].place, side: many[i].side, name: many[i].name, round: 3, text: CRIES[id - 1], age: [21000, 94000, 140000][id - 1], here: true, ...more });
  send("reports", { rows: has("noreports") ? [] : [cry(1, 4), cry(2, 1, { by: "Vale Orin" }), ...(has("many") ? [cry(3, 3, { code: "P3XWA" })] : [])] });
  if (has("taken")) {
    send("report", cry(1, 4, { by: "Rosa Imani", mine: true }));
    send("lines", { id: 1, rows: [{ from: 0, name: many[4].name, text: CRIES[0] }, { from: 1, name: "Rosa Imani", text: pick("I see you, one minute", "เห็นแล้ว ขอ 1 นาที") }] });
  }
}

function playChat(send) {
  const own = side === 1 ? 1 : 2;
  send("heads", has("head") ? [1, 2] : [3, 4]);
  if (has("stuck")) send("unstuck", true);
  send("said", { to: 1, place: own + 2, text: pick("Left side, two of them", "ฝั่งซ้าย มาสองคน") });
  send("said", { to: 1, place: own, text: pick("On my way", "กำลังไป") });
  if (query.get("chat") === "council") {
    send("said", { to: 2, place: own, text: CRIES[0] });
    send("asked", has("nobody") ? 0 : 3);
    if (has("by")) (send("taken", "Rosa Imani"), send("said", { to: 2, place: 0, text: pick("I see you, one minute", "เห็นแล้ว ขอ 1 นาที"), name: "Rosa Imani" }));
    if (has("wish")) send("wish", { what: value("wish", 1), side: 3 - side, ms: 60000 });
  }
  if (!has("shut")) send("chat", true);
}

function room(code, a, b, more) {
  return { code, state: 1, mode: 1, arena: 1, size: 5, need: 3, a, b, countA: 4, countB: 3, scoreA: 0, scoreB: 0, round: 0, password: false, left: 84000, counting: false, time: 300, field: 60, base: 60, final: 60, weapons: 1, locker: 4, revives: 1, friendly: false, story: [pick("Dock war", "ศึกท่าเรือ"), 4, 4], ...worth, rank: true, enough: 3, paused: false, ...more };
}

const duels = () => [
  { id: 1, a: GANGS[2], b: GANGS[0], arena: 1, size: 10, need: 3, weapons: 2, left: 521000 },
  { id: 2, a: GANGS[0], b: GANGS[long ? 6 : 1], arena: 4, size: 5, need: 5, weapons: 3, kit: 1, left: 63000, mine: true },
];

function playWindow(take) {
  const send = (action, data) => take({ action, value: data });
  const view = query.get("window");
  const inside = has("inside") || (view === "lobby" && !has("council"));
  const none = { id: 0, name: section("side_citizens").match(/"([^"]*)"/)[1], tag: "?" };
  const open = (n) => ({ id: 0, name: pick(`Side ${n}`, `ฝั่ง ${n}`), tag: String(n) });
  const count = Math.max(0, size - (has("count") || has("full") ? 0 : 1));
  const rooms = [
    room("K7QF2", GANGS[0], GANGS[1], { size, countA: size, countB: count, counting: has("count") ? true : false, left: has("count") ? 8400 : 84000, state: has("running") ? 2 : 1, scoreA: has("running") ? 1 : 0, paused: has("paused"), planned: has("planned") ? 1290 : undefined }),
    room("P3XWA", GANGS[2], none, { mode: 2, arena: 4, size: 10, countA: 6, countB: 8, left: 212000 }), room("M9TQB", open(1), open(2), { mode: 3, arena: 2, size: 15, countA: 9, countB: 7, password: true, left: 122000, ...(has("stands") ? { state: 2, stands: true, scoreB: 2 } : {}) }),
    room("Z2KDE", GANGS[3], GANGS[4], { state: 2, arena: 5, size: 5, countA: 5, countB: 5, scoreA: 2, scoreB: 1, stands: true }),
  ];
  if (has("many")) for (let i = 0; i < 12; i += 1) rooms.push(room(`Q${10 + i}AA`, GANGS[i % 7], GANGS[(i + 3) % 7], { arena: 1 + (i % 5), size: 5 + (i % 4) * 5, countA: i % 5, countB: i % 4 }));
  send("window", { council: has("council"), gangs: has("nogang") ? [] : [1], citizen: has("nogang"), rooms: has("none") ? [] : rooms, inside: inside ? "K7QF2" : undefined, gang: !has("nogangs"), leads: has("leader") ? (has("two") ? [1, 5] : [1]) : undefined, challenges: has("leader") && has("duels") ? duels() : undefined, me: 1, others: !has("alone"), more: has("extra") ? [["crates", pick("Crates won", "กล่องที่ชิงได้")]] : [] });
  send("crew", { code: "K7QF2", people: people().filter((row) => row.side === 1 || Math.ceil(row.place / 2) <= count).map((row, i) => ({ ...row, rate: i === 4 ? -1 : row.rate })), meetings: has("first") ? [] : [[3, 1, 1], [2, 3, 2], [3, 2, 1], [1, 3, 2], [2, 2, 0]] });
  const answer = () => {
    send("gangs", GANGS);
    send("story", { a: 1, b: 2, story: has("nostory") ? false : { name: pick("Dock war", "ศึกท่าเรือ"), a: 4, b: 4 } });
    const at = 1766690640;
    send("locks", { sets: has("nosets") ? [] : [{ id: 1, name: pick("Weekend", "วันหยุด"), limits: weapons.map(() => 2) }, { id: 2, name: pick("No machetes", "ห้ามมีดยาว"), limits: weapons.map((entry, i) => (i === 3 ? 0 : entry.most)) }], log: has("nosets") ? [] : [{ name: long ? LONG : "Ken Osei", weapon: 2, label: "Pool cue", count: 6, round: 3, at }, { name: "Mek Thong", weapon: 8, label: "Golf club", count: 0, round: 2, at: at - 200 }, { name: "Tom Hale", weapon: 4, label: "Machete", count: 3, round: 1, at: at - 520 }] });
  };
  if (view === "create" || view === "limits") {
    if (has("challenge")) toChallenge();
    else to("create");
    answer();
    if (!has("empty")) Object.assign(desk.draft, { a: GANGS[0], b: GANGS[1] });
    if (view === "limits") to("limits");
  } else setTimeout(answer, 60);
  if (query.get("part")) book.part = query.get("part");
  if (["ranking", "history", "schedule"].includes(view)) to(view);
  if (view === "person") toPerson({ number: value("who", 1) });
  if (query.get("lens")) setTimeout(() => (book.lens = query.get("lens")), 400);
  if (view === "lobby") Object.assign(desk, { seen: "K7QF2", view: "lobby" });
  Object.assign(window.mock, { send });
}

export function play(take, skip) {
  const answer = library({ gangs: GANGS, names: NAMES, long: long && LONG, has, pick });
  const asked = (name, body) => {
    if (name === "find" && !has("silent")) setTimeout(() => take({ action: "found", value: { kind: body.kind, number: body.number, data: has("broken") ? false : answer(body.kind, body.args, 1) } }), value("wait", 60));
    if (name === "amend") setTimeout(() => take({ action: "amended", value: { code: body.code, ok: true } }), 60);
  };
  let rows = planned();
  const plans = () => take({ action: "plans", value: { rows, today: 20261225, minute: 1242, may: has("council") ? rows.filter((row) => row.id && !row.code && row.id !== 1).map((row) => row.id) : [] } });
  const doing = asked;
  const all = (name, body) => {
    doing(name, body);
    if (name === "do" && body[0] === 26 && !has("silent")) setTimeout(plans, value("wait", 60));
    if (name === "do" && body[0] === 27) (rows = rows.filter((row) => row.id !== body[1]), setTimeout(plans, 60));
    if (name === "do" && body[0] >= 30) setTimeout(() => take({ action: "challenges", value: desk.duels.filter((one) => one.id !== body[1]) }), 60);
    if (name === "create" && body.challenge) setTimeout(() => (take({ action: "challenged", value: true }), take({ action: "challenges", value: [{ ...duels()[1], own: true, b: desk.draft.b, size: body.size }] })), 60);
    if (name === "create" && body.day) {
      rows = [...rows, { id: 99, left: 90000, arena: body.arena, size: body.size, mode: body.mode, a: desk.draft.a, b: desk.draft.b, day: body.day, minute: body.minute, note: body.note }].sort((a, b) => a.day - b.day || a.minute - b.minute);
      setTimeout(() => (take({ action: "planned", value: true }), plans()), 60);
    }
  };
  window.mock = { take, app, here, desk, book, asked: all };
  if (has("screen")) playMatch(take, skip);
  if (has("window")) playWindow(take);
  if (has("report")) take({ action: "ask", value: { report: 1, code: "K7QF2", name: nameOf(0), text: CRIES[0], round: 3, seconds: 60, key: "Y" } });
  if (has("ask")) take({ action: "ask", value: { code: "K7QF2", arena: 1, size: 5, a: GANGS[0], b: GANGS[1], seconds: 20, key: "Y" } });
}
