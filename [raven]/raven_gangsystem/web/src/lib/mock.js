// The page in a browser without the game: made-up gangs and a small stand-in for the server.
// ?page=board  ?off=history,reserve  ?as=alone|member|leader  ?view  ?invite  ?banner=1  ?theme=#e5484d
// ?logo=upload,link  ?fields=name:gang:50000:bank:14:ask,shape:nobody: who, price, account, days, ask, the last ones can be left out
// ?asks=name,logo: they wait for the council  ?still=name: too early for the next change  ?council=see,edit_color: its rights
import locale from "virtual:mock-locale";
import { setMock } from "./nui.js";

const query = new URLSearchParams(location.search);
const off = (query.get("off") || "").split(",").filter(Boolean);
const as = query.get("as") || "leader";
const NOW = query.get("now") ? Number(query.get("now")) : Math.floor(Date.now() / 1000);
const DAY = 86400;

const RIGHTS = [
  ["invite", "people", "invite"],
  ["kick", "people", "kick"],
  ["rank", "people", "promote"],
  ["reserve", "people", "reserve"],
  ["seen", "people", "seen"],
  ["notice", "gang", "notice"],
  ["edit", "gang"],
  ["history", "gang", "history"],
  ["car_take", "cars", "cars"],
  ["car_put", "cars", "cars"],
  ["car_remove", "cars", "cars"],
  ["car_rules", "cars", "carRules"],
  ["car_lock", "cars", "carLock"],
  ["vault_open", "vault", "vault"],
  ["vault_put", "vault", "vault"],
  ["vault_take", "vault", "vault"],
  ["vault_craft", "vault", "vault"],
  ["bank_see", "bank", "bank"],
  ["bank_in", "bank", "bank"],
  ["bank_out", "bank", "bank"],
  ["bank_bill", "bank", "bankBills"],
  ["bank_manage", "bank", "bank"],
  ["ticket_trade", "goods", "tickets"],
  ["shop_buy", "goods", "shop"],
  ["welfare_take", "goods", "welfare"],
  ["reward_take", "goods", "prizes"],
];
const WHOLE = { carRules: "cars", carLock: "cars", bankBills: "bank", shop: "tickets" };
const ALL = RIGHTS.map((r) => r[0]);
const COUNCIL = ["see", "create", "edit", "disband", "restore", "add", "kick", "rank", "wait", "protect", "log", "story", "score", "points", "reset", "prize", "logo", "ask", "edit_name", "edit_tag", "edit_color", "edit_shape", "edit_logo"];
const DEEDS = "created disbanded restored joined added left kicked rank leader reserve main rights notice name tag look tier most marks protected unprotected wait_cleared story_new story_edit story_start story_pause story_resume story_end story_cancel score car_lent car_given car_back car_gone car_lock car_unlock car_rules ticket_trade ticket_in ticket_out bought welfare_open welfare_take points points_reset reward reward_take month_won ticket_back logo_ask logo_yes logo_no field_ask field_yes field_no".split(" ");
const RIDES = "lent given back out in pound drop gone lock unlock rules".split(" ");

const names = "window board council create disband invite kick leave promote ranks reserve wait notice history profile seen protect marks story winrate banner stake cars carLend carGive carRules carLock carHistory vault vaultHistory vaultLimit vaultAnywhere radio bank bankBills tickets shop welfare ranking rankLog rankPeople prizes colorOwn logo logoLink logoUpload cards job".split(" ");
const logoParts = query.has("logo") ? ["", ...query.get("logo").split(",")] : [];
const features = Object.fromEntries(names.map((name) => [name, name.startsWith("logo") ? logoParts.includes(name.slice(4).toLowerCase()) : !["cards", "job"].includes(name) && !off.includes(name)]));
if (!features.story) features.winrate = features.banner = features.stake = false;
if (!features.cars) features.carLend = features.carGive = features.carRules = features.carLock = features.carHistory = false;
if (!features.vault) features.vaultHistory = features.vaultLimit = features.vaultAnywhere = false;
if (!features.bank) features.bankBills = false;
if (!features.tickets) features.shop = false;
if (!features.ranking) features.rankLog = features.rankPeople = features.prizes = false;
const on = (name) => features[name];

const listed = (name) => (query.get(name) || "").split(",").filter(Boolean);
const fields = { name: { by: "council" }, tag: { by: "council" }, color: { by: "council" }, shape: { by: "gang" }, logo: { by: "gang" } };
for (const line of listed("fields")) {
  const [name, by, price, from, days, ask] = line.split(":");
  fields[name] = { by, price: Number(price) || undefined, from: Number(price) ? from : undefined, days: Number(days) || undefined, ask: ask === "ask" || undefined };
}
const tiers = (list) => list.map(([name, members, reserve]) => ({ name, members, reserve: on("reserve") ? reserve : 0, off: [], fields }));
const letters = tiers([["S", 20, 4], ["A", 20, 4], ["B", 20, 2], ["C", 15, 0], ["F", 10, 0]]);
const ranks = [
  { name: "leader", label: "Leader", rights: ALL },
  { name: "deputy", label: "Deputy", rights: ["invite", "kick", "rank", "reserve", "seen", "notice", "history", "car_take", "car_put", "car_rules", "vault_open", "vault_put", "vault_take", "vault_craft", "bank_see", "bank_in", "bank_out", "bank_bill", "ticket_trade", "shop_buy", "welfare_take", "reward_take"] },
  { name: "member", label: "Member", rights: ["invite", "seen", "history", "car_take", "car_put", "vault_open", "vault_put", "bank_see", "bank_in", "ticket_trade"] },
];
const kind = (name, label, more = {}) => ({ name, label, tiers: letters, ranks, reserve: ["seen"], off: [], ...more });

const config = {
  features,
  theme: query.get("theme") || "#0aaffb",
  scale: Number(query.get("scale")) || 1,
  sounds: false,
  columns: { joined: true, seen: on("seen"), sex: query.has("sex") },
  name: { least: 2, most: 24 },
  tag: { least: 2, most: 4 },
  notice: 200,
  reason: 80,
  editHours: 24,
  colors: ["ce702e", "d8a52c", "5ca854", "2c968c", "3f78c8", "7a62ce", "c25594", "8a92a0", "c4443c", "4a4f5c"],
  shapes: ["shield", "hex", "diamond", "disc", "flag", "cut"],
  logos: [],
  logo: on("logo") ? { base: "", up: "mock:", side: 512, least: 512, size: 512, small: 160, smallSize: 96 } : undefined,
  marks: on("marks") ? [{ name: "blacklist", label: "Blacklist", color: "red" }] : [],
  rights: RIGHTS.map(([name, group, feature], bit) => ({ name, bit, group, feature, whole: WHOLE[feature] })).filter((r) => !r.feature || on(r.feature)),
  types: [
    kind("gang", "Gang"),
    kind("family", "Family", { tiers: tiers([["Gold", 20, 0], ["Silver", 15, 0], ["Bronze", 10, 0]]) }),
    kind("mc", "MC"),
    kind("lady", "Women"),
  ].slice(0, Number(query.get("types")) || 4),
  create: on("create") ? { price: 50000, account: "bank", types: ["gang", "family"] } : null,
  perType: false,
  keep: 7,
  invite: on("invite") ? { id: true, distance: 5 } : null,
  wait: on("wait") ? { kick: 7, leave: 14, disband: 0 } : null,
  leaderPast: on("profile"),
  story: on("story") ? { fights: 9, need: 5, days: 4, text: 120, stake: on("stake") ? 1000000000 : undefined, seconds: 5, least: 1, rateDays: 0 } : undefined,
  council: { rights: COUNCIL, off: [...(on("story") ? [] : ["story", "score"]), ...(on("logo") ? [] : ["edit_logo"]), ...(fields.logo.ask ? [] : ["logo"]), ...(Object.values(fields).some((f) => f.ask) ? [] : ["ask"])], public: query.get("public") !== "0", ownGang: false },
  deeds: DEEDS,
  groups: ["people", "ranks", "gang", ...(on("story") ? ["stories"] : []), ...(on("cars") ? ["cars"] : []), ...(on("tickets") || on("welfare") ? ["goods"] : []), ...(on("ranking") ? ["points"] : [])],
  ranking: on("ranking") ? {
    groups: [{ name: "zone", label: "Zones" }, { name: "story", label: "Stories" }, { name: "event", label: "Events" }].slice(0, Number(query.get("groups")) || 3).concat(query.has("many") ? ["Races", "Deliveries", "Robberies", "Street art", "Fishing", "Night market"].map((label, i) => ({ name: `g${i}`, label })) : []),
    monthly: query.get("reset") !== "never", most: 100000, places: 100, things: 10, together: 60, reason: 120,
  } : undefined,
  goods: on("tickets") || on("welfare") || on("prizes") ? { items: "", itemExt: ".png", cars: "", carExt: ".png", times: 100 } : undefined,
  cars: on("cars") ? { images: "", ext: ".png", list: RIDES } : undefined,
  vault: on("vault") ? { images: "", ext: ".png" } : undefined,
  whys: ["left", "kicked", "disbanded", "removed"],
};

const GANGS = [
  ["gang", "A", "Harbour Hawks", "HWK", "ce702e", "shield"],
  ["gang", "S", "Vinewood Exiles", "VX", "7a62ce", "hex", 18, ["blacklist"]],
  ["gang", "S", "Kings of Davis", "KNG", "d8a52c", "cut", 22],
  ["gang", "A", "Grove Runners", "GRV", "5ca854", "flag", 17, null, 5],
  ["gang", "A", "Northside Crew", "NSC", "3f78c8", "disc", 12],
  ["gang", "B", "Salt Tide", "SALT", "2c968c", "hex", 9],
  ["gang", "B", "Rosewood", "RSW", "c25594", "diamond", 14],
  ["gang", "B", "Old Town", "OLD", "8a92a0", "disc", 11],
  ["gang", "C", "Ember", "EMB", "c4443c", "flag", 7],
  ["gang", "F", "Night Shift", "NS", "4a4f5c", "shield", 4],
  ["family", "Gold", "Casa Moretti", "MOR", "c4443c", "shield", 16],
  ["family", "Bronze", "The Lindqvists", "LND", "3f78c8", "flag", 6],
  ["mc", "A", "Iron Saints", "ISMC", "8a92a0", "disc", 15],
  ["lady", "B", "Black Orchids", "ORC", "7a62ce", "diamond", 8],
];

const tierOf = (type, name) => config.types.find((k) => k.name === type)?.tiers.find((k) => k.name === name);
const board = new Map();
GANGS.forEach(([type, tier, name, tag, color, shape, count, marks, protect], i) => {
  const room = tierOf(type, tier);
  if (!room) return;
  board.set(i + 1, {
    id: i + 1, type, tier, name, tag, color, shape, count: count || 0, most: room.members, spares: room.reserve, created: NOW - (60 - i) * DAY,
    marks: on("marks") ? marks || undefined : undefined, protect: on("protect") && protect ? NOW + protect * DAY : undefined,
  });
});

const drawn = (inner) => `data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'>${inner}</svg>`.replaceAll("#", "%23");
const LOGOS = {
  1: drawn("<path d='M50 6 90 30 78 62 50 94 22 62 10 30z' fill='#3b1d0c'/><path d='M50 14 82 33 72 59 50 84 28 59 18 33z' fill='#ce702e'/><path d='M50 24c10 6 20 8 26 10-4 10-12 14-18 15l-8 24-8-24c-6-1-14-5-18-15 6-2 16-4 26-10z' fill='#fff4e6'/>"),
  3: drawn("<path d='M12 30 32 50 50 16 68 50 88 30 80 80H20z' fill='#d8a52c' stroke='#5b3f06' stroke-width='4' stroke-linejoin='round'/><circle cx='50' cy='64' r='7' fill='#5b3f06'/>"),
  5: drawn("<circle cx='50' cy='50' r='42' fill='#16243f'/><path d='M50 14 60 46 86 50 60 56 50 86 40 56 14 50 40 46z' fill='#8fb8ff'/>"),
};
if (on("logo")) {
  for (const id of query.has("bare") ? [3, 5] : [1, 3, 5]) board.get(id).logo = LOGOS[id];
}
const wished = (to) => ({ to, by: "Gavin Porter", at: NOW - 5 * 3600 });
const WISHES = { name: "Night Hawks", tag: "NHK", color: "3f78c8", shape: "hex", logo: LOGOS[5] };
if (listed("asks").length > 0) board.get(1).asks = Object.fromEntries(listed("asks").map((name) => [name, wished(WISHES[name])]));
if (listed("still").length > 0) board.get(1).tills = Object.fromEntries(listed("still").map((name) => [name, NOW + 5 * DAY]));

const LAST = { 1: "wwlwdww", 2: "wwwwlw", 3: "wlwwlwc", 4: "llwd", 5: "lw", 6: "llll", 13: "wwl" };
const count = (text, letter) => text.split(letter).length - 1;
function record(id) {
  const line = board.get(id);
  if (line && on("winrate") && LAST[id]) line.record = { won: count(LAST[id], "w"), lost: count(LAST[id], "l"), draw: count(LAST[id], "d"), last: LAST[id].slice(-7) };
}
for (const id of board.keys()) record(id);

const face = (id) => {
  const { name, tag, color, shape, logo } = board.get(id);
  return { id, name, tag, color, shape, logo };
};
const tale = (id, a, b, state, sa, sb, name, from, till, more = {}) => ({
  id, a: face(a), b: face(b), state, sa, sb, name, fights: 9, need: 5, from: NOW + from * 3600, till: NOW + till * 3600, at: state > 3 ? NOW + till * 3600 : undefined,
  count: "Everybody of the other gang is down, one point", place: "Terminal, the harbour", stake: on("stake") ? 250000 : undefined, by: "Navin Sax", created: NOW + (from - 20) * 3600,
  points: sa + sb > 0 ? [{ at: NOW - 3600, a: sa, b: sb, by: "Aruni Page", council: true }, { at: NOW - 9000, a: Math.max(0, sa - 1), b: sb, by: "Navin Sax", council: true }] : [], ...more,
});
let tales = !on("story") ? [] : [
  tale(1, 1, 4, 2, 3, 1, "The dock war", -30, 52),
  tale(2, 2, 3, 2, 2, 4, "Crown and exile", -50, 20),
  tale(3, 5, 7, 3, 1, 1, "River line", -12, 80),
  tale(4, 6, 8, 1, 0, 0, "Old town by night", 28, 124),
  tale(5, 1, 2, 4, 5, 2, "First blood", -300, -200),
  tale(6, 3, 1, 4, 3, 5, "Davis nights", -420, -340),
  tale(7, 1, 5, 4, 2, 2, "Fog", -700, -600),
  tale(8, 4, 1, 4, 5, 1, "Runners", -900, -820),
  tale(9, 3, 6, 5, 1, 0, "Unfinished", -990, -940),
];
const cardOf = ({ count: none, place, stake, by, created, points, ...rest }) => rest;
function told(story, what) {
  tales = tales.map((s) => (s.id === story.id ? story : s));
  if (story.state === 4 && what === "end") {
    for (const [gang, us, them] of [[story.a.id, story.sa, story.sb], [story.b.id, story.sb, story.sa]]) {
      LAST[gang] = (LAST[gang] || "") + (us > them ? "w" : us < them ? "l" : "d");
      record(gang);
      post("board", { id: gang, gang: { ...board.get(gang) }, rev: ++rev });
      if (gang === 1) moved();
    }
  }
  post("story", { story: cardOf(story) });
  if (what && on("banner")) post("banner", { story: cardOf(story), what });
  return true;
}

const person = (n, name, rank, joined, by, seen, more = {}) => ({ n, name, rank, joined: NOW - joined * DAY, by, sex: n % 3 ? "m" : "f", on: seen === 0 || undefined, seen: on("seen") ? (seen === 0 ? NOW : NOW - seen * DAY) : undefined, ...more });
let members = [
  person(1, "Gavin Porter", 1, 52, null, 0),
  person(2, "May Sutherland", 2, 52, "Gavin Porter", 0),
  person(3, "Theo Barnes", 2, 45, "Gavin Porter", 1),
  person(4, "Tom Tanner", 3, 33, "May Sutherland", 0),
  person(5, "Noah Reed", 3, 30, "May Sutherland", 0),
  person(6, "Pim Chandler", 3, 23, "Theo Barnes", 3),
  person(7, "Banks Goodwin", 3, 21, "Theo Barnes", 12),
  person(8, "Mara Lindholm", 3, 17, "May Sutherland", 16),
  person(9, "Fay Waters", 3, 4, "May Sutherland", 0, { reserve: true }),
  person(10, "Oak Mercer", 3, 2, "May Sutherland", 2, { reserve: true }),
];
if (!on("reserve")) members = members.map(({ reserve, ...m }) => m);

const HOUR = 3600;
const auto = (plate, name, label, kind, state, more = {}) => ({ plate, name, label, class: kind, type: "automobile", state, place: "Legion Square", fuel: 80, engine: 96, body: 91, ...more });
let cars = [
  auto("HWK 001", null, "Sultan RS", 6, "out", { given: true, by: "Gavin Porter", with: "Tom Tanner", since: NOW - 2 * HOUR, last: "May Sutherland", engine: 94, body: 88, least: 2, people: [4, 5] }),
  auto("DOCK 88", "The Van", "Burrito", 12, "garage", { given: true, by: "May Sutherland", last: "Noah Reed", locked: on("carLock") || undefined }),
  auto("44 PMC", null, "Bati 801", 8, "garage", { by: "Tom Tanner", last: "Tom Tanner", mine: as === "member" || undefined }),
  auto("KRM 210", null, "Baller", 2, "pound", { by: "Gavin Porter", last: "Theo Barnes", mine: as === "leader" || undefined, engine: 41, body: 37 }),
  auto("SEA 9", "Tide", "Dinghy", 14, "out", { given: true, by: "Theo Barnes", with: "Theo Barnes", since: NOW - HOUR, last: "Mara Lindholm", least: 1 }),
  auto("OLD 71", null, "Sabre Turbo", 4, "garage", { by: "Mara Lindholm", place: "Paleto Bay", expires: NOW + 6 * DAY }),
];
if (query.get("fill") === "none") cars = [];
if (query.get("fill") === "much") {
  const long = "The one that Bartholomew Featherstonehaugh keeps behind the harbour";
  cars = Array.from({ length: 5 }, (_, i) => cars.map((c) => ({ ...c, plate: `${c.plate.slice(0, 6)}${i}`, name: i === 1 ? long : c.name, with: c.with && i === 1 ? "Bartholomew Featherstonehaugh" : c.with }))).flat();
}
const garage = [
  auto("GVN 01", null, "Schafter", 1, "garage", { lend: true, give: true }),
  auto("RNT 55", null, "Buffalo", 4, "garage", { lend: true, give: "It has an end date and can only be lent" }),
  auto("TMP 7", "Weekend", "Zentorno", 7, "pound", { lend: "Get it from the pound first", give: "Get it from the pound first" }),
];
const ride = (id, hours, what, by, more = {}) => ({ id, at: NOW - hours * HOUR, what: RIDES.indexOf(what) + 1, by, ...more });
let rides = [
  ride(9, 2, "out", "Tom Tanner", { place: "Legion Square", engine: 94, body: 88, fuel: 80 }),
  ride(8, 5, "in", "May Sutherland", { place: "Legion Square", engine: 94, body: 88, fuel: 82 }),
  ride(7, 7, "out", "May Sutherland", { place: "Pillbox", engine: 100, body: 100, fuel: 90 }),
  ride(6, 30, "pound", null, { place: "Pillbox" }),
  ride(5, 52, "rules", "Gavin Porter"),
  ride(4, 220, "given", "Gavin Porter"),
];

const much = query.get("fill") === "much";
const empty = query.get("fill") === "none";
const vaults = [
  { key: "gang", label: "Gang vault", icon: "users", used: empty ? 0 : 412, capacity: 1200, slotsUsed: empty ? 0 : 23, slots: 60 },
  { key: "gang_boss", label: "Leaders' vault", icon: "lucide:vault", used: empty ? 0 : 96, capacity: 300, slotsUsed: empty ? 0 : 9, slots: 20, least: 2 },
  ...(much ? [{ key: "third", label: "The one behind the third door of the harbour office", used: 299999, capacity: 300000, slotsUsed: 120, slots: 120, least: 1 }] : []),
];
const move = (id, hours, act, kindOf, item, label, amount, by) => ({ id, at: NOW - hours * HOUR, act, kind: kindOf, item, label, amount, by, staff: by === "@" || undefined });
const moves = {
  gang: [
    move(24, 1, 2, 1, "bandage", "Bandage", 12, "Tom Tanner"),
    move(23, 3, 1, 2, "money", "Cash", 25000, "May Sutherland"),
    move(22, 4, 1, 3, "WEAPON_BAT", "Baseball Bat", 2, "Noah Reed"),
    move(21, 9, 3, 1, "scrap", "Scrap metal", 40, "Theo Barnes"),
    move(20, 27, 2, 2, "black_money", "Dirty money", 8000, "Gavin Porter"),
    move(19, 30, 1, 1, "scrap", "Scrap metal", 120, much ? "Bartholomew Featherstonehaugh of the Harbour" : "Pim Chandler"),
    move(18, 51, 4, 1, "scrap", "Scrap metal", 5, "Theo Barnes"),
    move(17, 74, 1, 1, "radio", "Radio", 4, "@"),
    move(16, 80, 1, 1, "bread", "Bread", 30, null),
  ],
  gang_boss: [move(9, 6, 2, 3, "WEAPON_PISTOL", "Pistol", 1, "May Sutherland"), move(8, 49, 1, 3, "WEAPON_PISTOL", "Pistol", 3, "Gavin Porter"), move(7, 50, 1, 2, "money", "Cash", 140000, "Gavin Porter")],
};
if (much) moves.gang = Array.from({ length: 20 }, (_, i) => ({ ...moves.gang[i % 9], id: 60 - i }));
if (empty) moves.gang = moves.gang_boss = [];

let tickets = much ? 1284500 : empty ? 0 : 340;
const good = (n, kind, name, label, more = {}) => ({ n, kind, name, label, count: 1, ...more });
const long = "Reinforced ceramic plate carrier with the harbour patch";
const sold = empty ? [] : [
  good(1, 1, "bandage", "Bandage", { count: 10, price: 15 }),
  good(2, 1, "armour", much ? long : "Body armour", { price: 60 }),
  good(3, 2, "money", "Cash", { count: 25000, price: 120 }),
  good(4, 3, "WEAPON_BAT", "Baseball Bat", { price: 80 }),
  good(5, 3, "WEAPON_PISTOL", "Pistol", { count: 1, ammo: 48, price: 260 }),
  good(6, 1, "radio", "Radio", { count: 2, price: 30 }),
  good(7, 1, "lockpick", "Lockpick", { count: 5, price: 45 }),
  good(8, 3, "WEAPON_SMG", "SMG", { ammo: 90, price: 700, low: true, tier: "S" }),
  good(9, 4, "burrito", "Burrito", { class: 12, type: "automobile", price: 320, to: "both" }),
  good(10, 4, "sultanrs", "Sultan RS", { class: 6, type: "automobile", price: 900, to: "gang", low: true, tier: "S" }),
  ...(much ? Array.from({ length: 12 }, (_, i) => good(11 + i, 1 + (i % 3), `thing${i}`, `Thing number ${i + 1}`, { count: 3 * i + 1, price: 1000 * i + 5 })) : []),
];
let trades = empty ? [] : [
  { n: 1, kind: 1, name: "scrap", label: "Scrap metal", count: 10, tickets: 1, have: 64 },
  { n: 2, kind: 1, name: "copper", label: "Copper wire", count: 5, tickets: 2, have: 12 },
  { n: 3, kind: 1, name: "gold", label: much ? long : "Gold bar", count: 1, tickets: 25, have: 0 },
];
let store = empty ? [] : [
  { kind: 2, name: "money", label: "Cash", count: 40000 },
  { kind: 1, name: "bandage", label: "Bandage", count: 18 },
  { kind: 1, name: "armour", label: much ? long : "Body armour", count: 6 },
  { kind: 3, name: "WEAPON_PISTOL", label: "Pistol", count: 2 },
  ...(much ? Array.from({ length: 14 }, (_, i) => ({ kind: 1, name: `thing${i}`, label: `Thing number ${i + 1}`, count: 7 * i + 1 })) : []),
];
const signed = [["Pim Chandler", 50], ["Theo Barnes", 31], ["May Sutherland", 26], ["Noah Reed", 4]].map(([name, hours]) => ({ name: much && hours === 26 ? "Bartholomew Featherstonehaugh of the Harbour" : name, at: NOW - hours * 3600 }));
const signs = empty ? [] : much ? Array.from({ length: 5 }, (_, i) => signed.map((s) => ({ ...s, at: s.at - i * 60 }))).flat() : signed;
let mineSigned = false;
const levels = [
  { signs: 3, goods: [{ kind: 2, name: "money", label: "Cash", count: 40000 }, { kind: 1, name: "bandage", label: "Bandage", count: 20 }, ...(much ? [{ kind: 1, name: "bandage", label: "Bandage", count: 5 }] : [])] },
  { signs: 6, goods: [{ kind: 1, name: "armour", label: "Body armour", count: 10 }, { kind: 3, name: "WEAPON_BAT", label: "Baseball Bat", count: 4 }] },
  { signs: 10, goods: [{ kind: 3, name: "WEAPON_PISTOL", label: "Pistol", count: 3 }, { kind: 2, name: "money", label: "Cash", count: 150000 }, { kind: 1, name: "radio", label: "Radio", count: 6 }] },
  { signs: 15, low: true, tier: "S", goods: [{ kind: 4, name: "burrito", label: "Burrito", count: 1 }, { kind: 2, name: "money", label: "Cash", count: 500000 }].filter((g) => g.kind < 4) },
];

// Ranking. Points by month, board and group, older months are made from this one
const today = new Date(NOW * 1000);
const monthOf = (back) => {
  const at = new Date(today.getFullYear(), today.getMonth() - back, 1);
  return at.getFullYear() * 100 + at.getMonth() + 1;
};
const THIS = monthOf(0);
const oldMonths = empty ? [] : [1, 2, 3, 4].map(monthOf);
const people = ["Ivy Marlowe", "Dean Falk", "Sana Ode", "Chad Merry", much ? "Bartholomew Featherstonehaugh of the Harbour" : "Lalit Gold", "Rina Vale", "Otto Brand"].map((name, i) => ({ id: 200 + i, name }));
const pointsOf = {};
const scoreOf = (type, id) => ((pointsOf[type] ||= {})[id] ||= Object.fromEntries(config.ranking.groups.map((g) => [g.name, 0])));
if (on("ranking") && !empty) {
  [...board.values()].forEach((g, i) => config.ranking.groups.forEach((group, n) => (scoreOf(g.type, g.id)[group.name] = i === 9 ? 0 : ((g.id * 37 + n * 53 + 11) % 19) * 25 * (much ? 900 : 1))));
  people.forEach((p, i) => config.ranking.groups.forEach((group, n) => (scoreOf("*", p.id)[group.name] = ((i * 7 + n * 5 + 3) % 11) * 5)));
}
const holderOf = (type, id) => {
  if (type === "*") return people.find((p) => p.id === id);
  const { name, tag, color, shape, logo } = board.get(id);
  return { id, name, tag, color, shape, logo };
};
function standing(type, span, group) {
  const back = span ? oldMonths.indexOf(span) + 1 : 0;
  const rows = Object.entries(pointsOf[type] || {}).map(([id, groups]) => {
    const now = group ? groups[group] || 0 : Object.values(groups).reduce((a, b) => a + b, 0);
    return { ...holderOf(type, Number(id)), points: span === 0 ? now * 4 + Number(id) : back ? Math.round((now * ((Number(id) * back) % 7)) / 5) : now };
  });
  return rows.filter((row) => row.points > 0).sort((a, b) => b.points - a.points || a.id - b.id).map((row, i) => ({ ...row, place: i + 1 }));
}
const ownBoard = (type) => (type === "*" ? (mine() ? null : 202) : type === "gang" && mine() ? 1 : null);
let rankLog = [];
let logId = 100;
const logged = (type, id, hours, group, points, reason, who = 0, by) => ({ id: ++logId, board: type, at: NOW - hours * HOUR, what: 1, month: THIS, group, points, who, reason, by, holder: id ? holderOf(type, id) : undefined });
if (on("ranking") && !empty) {
  rankLog = [
    logged("gang", 2, 1, "zone", 25, "Terminal held for ten minutes"),
    logged("gang", 1, 3, "event", 50, "First place in the harbour race"),
    logged("gang", 4, 6, "story", -40, "Late for the story against the Harbour Hawks, nobody came for half an hour", 1, "Aruni Page"),
    { ...logged("gang", null, 20, null, 0, "New rules from today", 2, "Navin Sax"), what: 3 },
    { ...logged("gang", 6, 26, "zone", -75, "Wrong points of a broken zone", 1, "Navin Sax"), what: 2 },
    logged("gang", 3, 30, "story", 100, "Story won: Davis nights"),
    logged("gang", 5, 52, "zone", 25, null),
    logged("*", 200, 2, "event", 15, "Race won"),
    logged("*", 202, 9, "event", 5, "Took part in the race"),
  ];
}
const prizeOf = (kindOf, name, label, count = 1, more = {}) => ({ kind: kindOf, name, label, count, ...more });
const catalog = [
  ...["Bandage", "Body armour", "Bread", "Burger", "Cocktail", "Coffee", "Diamond ring", "Fishing rod", "Gold bar", "Handcuffs", "Lockpick", "Medikit", "Parachute", "Phone", "Radio", "Repair kit", "Rope", "Scratch card", "Tuning chip", "Water"].map((label) => prizeOf(1, label === "Body armour" ? "armour" : label.toLowerCase().replace(/ /g, "_"), label)),
  ...Array.from({ length: query.has("many") ? 2000 : 0 }, (_, i) => prizeOf(1, `item_${i}`, `Collector card ${i + 1}`)),
  prizeOf(2, "money", "Cash"), prizeOf(2, "bank", "Bank"), prizeOf(2, "black_money", "Dirty money"),
  ...[["BAT", "Baseball Bat"], ["KNIFE", "Knife"], ["PISTOL", "Pistol"], ["COMBATPISTOL", "Combat Pistol"], ["PUMPSHOTGUN", "Pump Shotgun"], ["CARBINERIFLE", "Carbine Rifle"]].map(([name, label]) => prizeOf(3, `WEAPON_${name}`, label, 1, { melee: name === "BAT" || name === "KNIFE" || undefined })),
  ...[["sultan", "Sultan", 1], ["sultanrs", "Sultan RS", 6], ["baller", "Baller", 2], ["bati", "Bati 801", 8], ["burrito", "Burrito", 12], ["burrito2", "Burrito", 12], ["comet2", "Comet", 6], ["dominator", "Dominator", 4], ["zentorno", "Zentorno", 7], ["mule", "Mule", 20], ["sanchez", "Sanchez", 8], ["felon", "Felon", 3]].map(([name, label, group]) => prizeOf(4, name, label, 1, { class: group, type: "car", code: name })),
].map(({ count, ...good }) => good);
let prizesSet = {};
const prizesConfig = (type) => empty ? [] : type === "*"
  ? [{ from: 1, to: 1, goods: [prizeOf(2, "money", "Cash", 25000)] }, { from: 2, to: 3, goods: [prizeOf(2, "money", "Cash", 10000)] }]
  : [
    { from: 1, to: 1, goods: [prizeOf(4, "sultanrs", "Sultan RS", 1, { class: 6, type: "automobile", garage: "main" }), prizeOf(2, "money", "Cash", 100000)] },
    { from: 2, to: 2, goods: [prizeOf(2, "money", "Cash", 50000), prizeOf(3, "WEAPON_BAT", "Baseball Bat")] },
    { from: 3, to: 5, goods: [prizeOf(1, "armour", much ? long : "Body armour", 5)] },
  ];
let wonRows = !on("prizes") || empty ? [] : [
  { id: 61, thing: prizeOf(4, "sultanrs", "Sultan RS", 1, { class: 6, type: "automobile" }), month: oldMonths[0], board: "gang", place: 1, at: NOW - 6 * DAY, till: NOW + 24 * DAY, gang: 1, tag: "HWK" },
  { id: 60, thing: prizeOf(1, "armour", "Body armour", 5), board: "gang", why: "Best show of the summer", at: NOW - 9 * DAY, gang: 1, tag: "HWK" },
];
let rewardRows = !on("prizes") || empty ? [] : [
  { id: 61, board: "gang", at: NOW - 6 * DAY, month: oldMonths[0], place: 1, thing: wonRows[0].thing, who: 0, holder: holderOf("gang", 1) },
  { id: 60, board: "gang", at: NOW - 9 * DAY, reason: "Best show of the summer", thing: wonRows[1].thing, who: 2, by: "Navin Sax", holder: holderOf("gang", 1) },
  { id: 59, board: "gang", at: NOW - 6 * DAY, month: oldMonths[0], place: 2, thing: prizeOf(2, "money", "Cash", 50000), who: 0, taken: NOW - 5 * DAY, taker: "Sam Marsh", holder: holderOf("gang", 2) },
  { id: 40, board: "gang", at: NOW - 40 * DAY, month: oldMonths[1], place: 3, thing: prizeOf(1, "armour", "Body armour", 5), who: 0, over: true, holder: holderOf("gang", 5) },
];
function pointed(type, id, change, group, reason, what = 1) {
  rankLog = [{ ...logged(type, id, 0, group, change, reason, 1, "Navin Sax"), what }, ...rankLog];
  post("rank", { board: type });
  return true;
}

let notice = on("notice") ? { text: "Eight o'clock at the harbour tonight. Bring two vans.", by: "May Sutherland", at: NOW - 7200 } : undefined;
let own = {};
const me = { leader: 1, member: 4 }[as];
let nextDeed = 40;
let rev = 1;

function head(id) {
  const line = board.get(id);
  line.cars = on("cars") ? 8 : undefined;
  line.vault = on("vault") || undefined;
  line.radio = on("radio") ? 912 : undefined;
  line.tickets = on("tickets") ? (id === 1 ? tickets : 25) : undefined;
  line.welfare = on("welfare") || undefined;
  if (id !== 1) return { ...line, main: line.count, spare: 0, tierSet: line.tier };
  const spare = members.filter((m) => m.reserve).length;
  Object.assign(line, { count: members.length });
  return { ...line, main: members.length - spare, spare, notice, ranks: on("ranks") ? own : undefined, tierSet: line.tier };
}

const maskOf = (list) => RIGHTS.reduce((sum, [name, , feature], i) => sum + (list.includes(name) && (!feature || on(feature)) ? 2 ** i : 0), 0);

function mine() {
  const m = members.find((k) => k.n === me);
  if (!m) return null;
  const rank = ranks[m.rank - 1];
  return { n: m.n, rank: m.rank, mask: maskOf((m.rank > 1 && own[rank.name]?.rights) || rank.rights) };
}

const councilMask = on("council") && query.get("council") !== "0" ? COUNCIL.reduce((sum, name, i) => sum + (query.has("council") && !listed("council").includes(name) ? 0 : 2 ** i), 0) : 0;
const wait = on("wait") && as === "alone" && query.has("wait") ? { till: NOW + 4 * DAY, why: 2 } : undefined;
const first = () => ({
  own: mine() ? { gang: head(1), me: mine(), members } : undefined,
  create: on("create") && !mine() ? true : undefined,
  council: councilMask,
  admin: query.has("admin") || undefined,
  away: query.has("away") ? Object.fromEntries(query.get("away").split(",").map((part) => [part, true])) : undefined,
  wait,
  now: NOW,
});

const post = (action, data) => setTimeout(() => window.postMessage({ action, ...data }, "*"), 60);

function moved(gone = [], rows = []) {
  const change = { id: 1, gone, head: head(1), rows };
  post("changed", { change, me: mine() });
  post("office", { change });
  post("board", { id: 1, gang: board.get(1), rev: ++rev });
}

const deed = (id, hours, what, by, who, before, after, council) => ({ id, at: NOW - hours * 3600, what: DEEDS.indexOf(what) + 1, by, who, before, after, council, tag: "HWK", gang: "Harbour Hawks" });
let deeds = [
  deed(30, 1, "reserve", "May Sutherland", "Oak Mercer"),
  deed(29, 2, "notice", "May Sutherland", null, null, "Eight o'clock at the harbour tonight. Bring two vans."),
  deed(28, 22, "kicked", "Gavin Porter", "Paul Windsor", null, "Sold our van"),
  deed(27, 30, "left", "Mint Dawson", "Mint Dawson"),
  deed(26, 52, "joined", "May Sutherland", "Oak Mercer"),
  deed(25, 75, "rank", "Gavin Porter", "May Sutherland", "Member", "Deputy"),
  deed(24, 99, "joined", "May Sutherland", "Fay Waters"),
  deed(23, 122, "tier", "Navin Sax", null, "B", "A", true),
  deed(22, 170, "rights", "Gavin Porter"),
  deed(21, 240, "marks", "Navin Sax", null, null, "", true),
  deed(20, 300, "name", "Gavin Porter", null, "Dock Hawks", "Harbour Hawks"),
  deed(19, 700, "joined", "Theo Barnes", "Banks Goodwin"),
];
deeds.unshift(deed(33, 1, "score", "Aruni Page", "Grove Runners", "2 : 1", "3 : 1", true), deed(32, 5, "story_edit", "Navin Sax", "Grove Runners", "need:4", "need:5", true), deed(31, 30, "story_start", null, "Grove Runners"));
deeds.splice(6, 0, deed(40, 40, "car_given", "Gavin Porter", "Gavin Porter", null, "HWK 001"), deed(41, 41, "car_lock", "Gavin Porter", null, null, "DOCK 88"));
const goodsDeed = (id, hours, what, by, thing, after, before) => ({ ...deed(id, hours, what, by, null, before, after), thing });
deeds.splice(2, 0,
  goodsDeed(50, 2, "welfare_take", "Gavin Porter", { kind: 1, name: "bandage", label: "Bandage", count: 2 }),
  goodsDeed(49, 3, "bought", "May Sutherland", { kind: 4, name: "burrito", label: "Burrito", count: 1, plate: "HWK 318" }, "320", "gang"),
  goodsDeed(48, 4, "welfare_open", "Noah Reed", undefined, "1"),
  goodsDeed(47, 4, "ticket_trade", "Tom Tanner", { kind: 1, name: "scrap", label: "Scrap metal", count: 120 }, "12"),
  deed(46, 5, "ticket_in", null, "The harbour run", null, "50"),
  deed(45, 5, "ticket_out", null, null, null, "10"),
);
if (on("ranking")) deeds.splice(1, 0, deed(63, 1, "points", undefined, "Late for the story", null, "-40", true), goodsDeed(62, 2, "reward_take", "Gavin Porter", prizeOf(4, "sultanrs", "Sultan RS", 1, { plate: "HWK 318" })), deed(61, 3, "month_won", null, null, String(monthOf(1)), "1"));
const GROUP = { points: "points points_reset reward reward_take month_won", goods: "ticket_trade ticket_in ticket_out bought welfare_open welfare_take", cars: "car_lent car_given car_back car_gone car_lock car_unlock car_rules", stories: "story_new story_edit story_start story_pause story_resume story_end story_cancel score", people: "joined added left kicked wait_cleared", ranks: "rank leader reserve main rights", gang: "created disbanded restored notice name tag look tier most marks protected unprotected" };

const past = [
  { type: "gang", name: "Harbour Hawks", tag: "HWK", color: "ce702e", shape: "shield", joined: NOW - 51 * DAY, left: NOW - DAY, why: 2, reason: "Sold our van" },
  { type: "gang", name: "Grove Runners", tag: "GRV", color: "5ca854", shape: "flag", joined: NOW - 103 * DAY, left: NOW - 67 * DAY, why: 1 },
  { type: "gang", name: "Old Town", tag: "OLD", color: "8a92a0", shape: "disc", joined: NOW - 144 * DAY, left: NOW - 106 * DAY, why: 3 },
];
let waits = [
  { key: 1, name: "Paul Windsor", till: NOW + 6 * DAY, at: NOW - DAY, why: 2, tag: "HWK", gang: "Harbour Hawks" },
  { key: 2, name: "Mint Dawson", till: NOW + 13 * DAY, at: NOW - 2 * DAY, why: 1, tag: "HWK", gang: "Harbour Hawks" },
];
let gone = [{ id: 90, type: "gang", name: "Paper Tigers", tag: "PT", color: "d8a52c", shape: "diamond", at: NOW - 3 * DAY, till: NOW + 4 * DAY, count: 6, cars: on("carLock") ? 1 : undefined }];

const other = (id) => Array.from({ length: board.get(id).count }, (_, i) => person(id * 100 + i, `${["Alex", "Sam", "Robin", "Kim", "Lee", "Chris", "Toni"][(id + i) % 7]} ${["Stone", "Marsh", "Vega", "Holt", "Pike"][(id * 3 + i) % 5]}`, i === 0 ? 1 : i < 3 ? 2 : 3, 40 - i, null, i % 4));

const LOOK = {
  ranking(type, span, group) {
    const at = span === false || span === null ? (config.ranking.monthly ? THIS : 0) : span;
    const rows = standing(type, at, group);
    return { type, span: at, month: THIS, till: Math.floor(new Date(today.getFullYear(), today.getMonth() + 1, 1).getTime() / 1000), months: oldMonths, rows, own: rows.find((row) => row.id === ownBoard(type)), count: rows.length };
  },
  rank_log: (type) => ({ rows: rankLog.filter((row) => row.board === type), more: false }),
  prizes: (type) => ({ type, prizes: prizesSet[type] || prizesConfig(type), set: !!prizesSet[type] || undefined, limits: query.has("admin") ? undefined : { account: 100000, item: 50, weapon: 1, vehicle: 0 } }),
  rewards: (type) => ({ rows: rewardRows.filter((row) => row.board === type), more: false }),
  won: () => ({ rows: mine() ? wonRows.map((row) => ({ ...row, may: has(1, "reward_take") })) : [] }),
  own: () => first(),
  board: () => ({ epoch: 1, rev, whole: true, rows: [...board.values()], gone: [] }),
  history: (id, group) => ({ rows: deeds.filter((d) => !group || GROUP[group].split(" ").includes(DEEDS[d.what - 1])), more: false }),
  log: () => ({ rows: deeds.filter((d) => d.council), more: false }),
  near: () => [{ id: 212, name: "Ivy Marlowe" }, { id: 87, name: "Dean Falk" }],
  past: (what, id) => {
    const waiting = what === "wait" && waits.find((w) => w.key === id);
    const member = what === "member" && members.find((m) => m.n === id);
    const now = member || (what === "me" && mine()) ? [{ ...board.get(1), joined: NOW - 33 * DAY, rank: "Member" }] : [];
    return { name: waiting?.name || member?.name || "Dean Falk", rows: past.slice(now.length), now, wait: waiting ? { till: waiting.till, why: waiting.why, key: waiting.key } : undefined };
  },
  staff: () => ({
    people: [
      { name: "Navin Sax", grade: "Head of the council", on: true, last: { at: NOW - 3600, what: DEEDS.indexOf("tier") + 1, before: "B", after: "A", tag: "HWK" } },
      { name: "Aruni Page", grade: "Senior", on: true, last: { at: NOW - 8000, what: 1, who: "Sana Ode", tag: "SALT" } },
      { name: "Chad Merry", grade: "Officer", last: { at: NOW - DAY, what: 22, who: "Paul Windsor" } },
      { name: "Lalit Gold", grade: "Clerk" },
    ],
    grades: [["Clerk", 1], ["Officer", 481], ["Senior", 2023], ["Head", 2047]].map(([label, mask], grade) => ({ job: "council", grade, label, mask })),
  }),
  office: (id) => ({ gang: head(id), members: id === 1 ? members : other(id) }),
  waits: () => waits,
  stories(over, last, gang) {
    if (!on("story")) return undefined;
    if (!over) return { rows: tales.filter((s) => s.state < 4).map(cardOf) };
    const rows = tales.filter((s) => s.state > 3 && (!gang || s.a.id === gang || s.b.id === gang)).sort((a, b) => b.at - a.at);
    const from = last ? rows.findIndex((s) => s.id === last.id) + 1 : 0;
    return { rows: rows.slice(from, from + 20).map(cardOf), more: rows.length > from + 20 && { at: rows[from + 19].at, id: rows[from + 19].id } };
  },
  story: (id) => tales.find((s) => s.id === id),
  gone: () => gone,
  cars: (id) => ({ rows: id === 1 ? cars : id === 90 ? [cars[1]] : [], most: 8 }),
  rides: () => ({ rows: rides, more: false }),
  vaults: () => ({
    rows: vaults.filter((v) => as !== "member" || !v.least),
    day: on("vaultLimit") && as === "member" ? [{ what: "items", most: 50, left: 38 }, { what: "weapons", most: 2, left: 2 }, { what: "accounts", most: 10000, left: 2000 }] : undefined,
  }),
  stored: (id, key, before) => ({ rows: before ? moves[key].map((m) => ({ ...m, id: m.id - 30 })) : moves[key] || [], more: much && !before && key === "gang" ? 41 : false }),
  shop: (id) => ({ rows: on("shop") ? sold : [], trades: id === 1 && has(1, "ticket_trade") ? trades : [] }),
  welfare() {
    const names = mineSigned ? [...signs, { name: "Gavin Porter", at: NOW }] : signs;
    if (query.has("noplan")) return { store };
    return { store, how: query.get("how") || "week", till: query.get("how") === "once" ? undefined : NOW + 3 * DAY, days: 3, signs: names.length, names, mine: mineSigned || undefined, why: as === "member" ? "welfare_days" : undefined, levels: levels.map((l) => ({ ...l, open: (!l.low && names.length >= l.signs) || undefined })) };
  },
  taken: () => ({ rows: deeds.filter((d) => DEEDS[d.what - 1] === "welfare_take" || DEEDS[d.what - 1] === "welfare_open"), more: false }),
  choices: () => ({ rows: garage.map(({ lend, give, ...car }) => ({ ...car, lend: on("carLend") ? lend : undefined, give: on("carGive") ? give : undefined })) }),
};

function has(id, right) {
  const bit = RIGHTS.findIndex((r) => r[0] === right);
  return id === 1 && !!mine() && Math.floor(mine().mask / 2 ** bit) % 2 === 1;
}

function driven(plate, change) {
  cars = change ? cars.map((c) => (c.plate === plate ? { ...c, ...change } : c)) : cars.filter((c) => c.plate !== plate);
  post("cars", { id: 1 });
  return true;
}

const edit = (n, change) => {
  members = members.map((m) => (m.n === n ? { ...m, ...change } : m));
  moved([], members.filter((m) => m.n === n));
  return true;
};

let sentBig = 0;
const without = (asks, field) => {
  const rest = Object.fromEntries(Object.entries(asks || {}).filter(([name]) => name !== field));
  return Object.keys(rest).length > 0 ? rest : undefined;
};
const ACT = {
  reward_take(gang, id) {
    wonRows = wonRows.filter((row) => row.id !== id);
    rewardRows = rewardRows.map((row) => (row.id === id ? { ...row, taken: NOW, taker: "Gavin Porter" } : row));
    return {};
  },
  o_points(type, { id = 206, points, group, reason }) {
    const have = scoreOf(type, id);
    have[group] = Math.max(0, have[group] + points);
    return pointed(type, id, points, group, reason);
  },
  o_reset(type, { id, group, reason }) {
    for (const [key, have] of Object.entries(pointsOf[type] || {})) {
      if (id && Number(key) !== id) continue;
      for (const name of Object.keys(have)) if (!group || group === name) have[name] = 0;
    }
    return pointed(type, id, 0, group, reason, 2);
  },
  o_prizes(type, list) {
    const named = list && list.map((entry) => ({ ...entry, goods: entry.goods.map((good) => ({ ...catalog.find((one) => one.kind === good.kind && one.name === good.name), ...good })) }));
    prizesSet = { ...prizesSet, [type]: named || undefined };
    return pointed(type, null, 0, null, null, 3);
  },
  o_reward: () => true,
  invite: () => true,
  radio: () => true,
  vault_open: () => (post("close"), true),
  car_put(id, plate, give) {
    const { lend, give: may, ...car } = garage.splice(garage.findIndex((c) => c.plate === plate), 1)[0];
    cars = [...cars, { ...car, given: give || undefined, by: "Gavin Porter", mine: !give || undefined }];
    return driven(plate, {});
  },
  ticket_trade(id, n, times) {
    const trade = trades.find((k) => k.n === n);
    if (trade.have < trade.count * times) return undefined;
    trades = trades.map((k) => (k === trade ? { ...k, have: k.have - k.count * times } : k));
    tickets += trade.tickets * times;
    moved();
    return trade.tickets * times;
  },
  shop_buy(id, n, times, to) {
    const row = sold.find((k) => k.n === n);
    if (tickets < row.price * times || row.low) return undefined;
    tickets -= row.price * times;
    moved();
    return row.kind === 4 ? { plate: "HWK 482", to } : {};
  },
  welfare_sign() {
    mineSigned = true;
    post("welfare", { id: 1 });
    return true;
  },
  welfare_take(id, kindOf, name, amount) {
    const row = store.find((k) => k.kind === kindOf && k.name === name);
    if (!row || row.count < amount) return undefined;
    store = store.map((k) => (k === row ? { ...k, count: k.count - amount } : k)).filter((k) => k.count > 0);
    deeds = [{ ...goodsDeed(++nextDeed + 60, 0, "welfare_take", "Gavin Porter", { kind: kindOf, name, label: row.label, count: amount }) }, ...deeds];
    post("welfare", { id: 1 });
    return true;
  },
  car_back: (id, plate) => driven(plate),
  car_rules: (id, plate, { least, people }) => driven(plate, { least: least || undefined, people }),
  car_lock: (id, plate) => driven(plate, { locked: true }),
  car_unlock(id, plate) {
    if (id === 90) gone = gone.map((g) => ({ ...g, cars: undefined }));
    return driven(plate, { locked: undefined });
  },
  kick(id, n) {
    members = members.filter((m) => m.n !== n);
    moved([n]);
    return true;
  },
  leave() {
    members = members.filter((m) => m.n !== me);
    post("changed", { change: { id: 1, over: true } });
    return true;
  },
  rank: (id, n, rank) => edit(n, { rank }),
  reserve: (id, n, reserve) => edit(n, { reserve: reserve || undefined }),
  lead(id, n) {
    const old = members.find((m) => m.rank === 1);
    members = members.map((m) => (m.n === n ? { ...m, rank: 1, reserve: undefined } : m === old ? { ...m, rank: 2 } : m));
    moved([], members);
    return true;
  },
  notice(id, text) {
    notice = text ? { text, by: "Gavin Porter", at: NOW } : undefined;
    moved();
    return true;
  },
  ranks(id, given) {
    own = given;
    moved();
    return true;
  },
  logo_ticket: (id, big) => ((sentBig = big), "ticket"),
  ask_back: (id, field) => ACT.o_edit(id, { asks: without(board.get(id).asks, field) }),
  o_answer: (id, field, yes, value) => ACT.o_edit(id, { asks: without(board.get(id).asks, field), ...(yes ? { [field]: value } : {}) }),
  edit(id, given) {
    const { asks, tills } = board.get(id);
    const out = { asks: { ...asks }, tills: { ...tills } };
    for (const [name, value] of Object.entries(given)) {
      const rule = fields[name];
      if (value && rule.ask) out.asks[name] = { ...wished(value), at: NOW };
      else out[name] = value;
      if (value && !rule.ask && rule.days) out.tills[name] = NOW + rule.days * DAY;
    }
    if (Object.keys(out.asks).length === 0) out.asks = undefined;
    return ACT.o_edit(id, out);
  },
  o_edit(id, given) {
    const line = { ...board.get(id), ...given };
    if (given.most === false) line.most = tierOf(line.type, line.tier).members;
    board.set(id, line);
    if (id === 1) moved();
    else {
      post("board", { id, gang: line, rev: ++rev });
      post("office", { change: { id, head: head(id) } });
    }
    return true;
  },
  disband(id) {
    const line = board.get(id);
    board.delete(id);
    if (id === 1) members = [];
    gone = [{ ...line, at: NOW, till: NOW + 7 * DAY }, ...gone];
    post("board", { id, rev: ++rev });
    post("office", { change: { id, over: true } });
    post("changed", { change: { id, over: true } });
    return true;
  },
  create(given) {
    const id = Math.max(...board.keys()) + 1;
    const room = tierOf(given.type, given.tier) || config.types.find((k) => k.name === given.type).tiers.slice(-1)[0];
    board.set(id, { ...given, id, tier: room.name, count: 1, most: given.most || room.members, spares: room.reserve, created: NOW });
    post("board", { id, gang: board.get(id), rev: ++rev });
    return id;
  },
  o_add: () => true,
  o_protect: (id, till) => ACT.o_edit(id, { protect: till || undefined }),
  o_restore(id) {
    const line = gone.find((g) => g.id === id);
    gone = gone.filter((g) => g !== line);
    board.set(id, { ...line, tier: "F", most: 10, spares: 0, created: NOW });
    post("board", { id, gang: board.get(id), rev: ++rev });
    return true;
  },
  s_new(a, b, given) {
    const id = Math.max(...tales.map((s) => s.id)) + 1;
    const story = { id, a: face(a), b: face(b), state: given.from ? 1 : 2, sa: 0, sb: 0, by: "Navin Sax", created: NOW, points: [], ...given, from: given.from || NOW, need: given.need || undefined };
    tales = [...tales, story];
    told(story, given.from ? null : "start");
    return id;
  },
  s_edit: (id, given) => told({ ...LOOK.story(id), ...given }),
  s_move(id, to) {
    const state = { start: 2, pause: 3, finish: 4, cancel: 5 }[to];
    return told({ ...LOOK.story(id), state, at: state > 3 ? NOW : undefined }, { start: "start", finish: "end" }[to]);
  },
  s_score(id, [sa, sb], seen) {
    const story = LOOK.story(id);
    if (seen[0] !== story.sa || seen[1] !== story.sb) return undefined;
    const ends = story.state < 4 && story.need && Math.max(sa, sb) >= story.need;
    return told({ ...story, sa, sb, state: ends ? 4 : story.state, at: ends ? NOW : story.at, points: [{ at: NOW, a: sa, b: sb, by: "Navin Sax", council: true }, ...story.points] }, ends ? "end" : "score");
  },
  o_wait(key) {
    waits = waits.filter((w) => w.key !== key);
    return true;
  },
};

export function start() {
  const real = window.fetch;
  window.fetch = async (url, given) => (String(url).startsWith("mock:") ? new Response(JSON.stringify({ logo: URL.createObjectURL(given.body.slice(0, sentBig)) })) : real(url, given));
  document.body.style.background = "radial-gradient(120% 90% at 30% 10%, #2a3546, #11151d 70%)";
  setMock((name, given) => {
    const body = JSON.parse(JSON.stringify(given));
    if (name === "ready") return { locale, config };
    if (name === "goods") return { list: catalog };
    if (name !== "ask") return {};
    const list = body.event === "look" ? LOOK : ACT;
    const run = list[body.what] || list[String(body.what).replace(/^o_/, "")];
    // The server takes numbers, texts and small lists, never a whole gang
    const args = body.args || [];
    if (args.some((arg) => arg && typeof arg === "object" && arg.members !== undefined)) return { why: "no_gang" };
    if (typeof args[0] !== "number" && ["history", "office", "story", "s_new", "s_edit", "s_move", "s_score", "cars", "rides", "choices", "car_put", "vaults", "stored", "vault_open", "radio", "shop", "welfare", "taken", "ticket_trade", "shop_buy", "welfare_sign", "welfare_take"].includes(body.what)) return { why: "no_gang" };
    const value = run?.(...args);
    return value === undefined ? { why: "failed" } : { value: JSON.parse(JSON.stringify(value)) };
  });
  if (!query.has("closed")) post("open", { page: query.get("page") || "mine", data: first(), viewOnly: query.has("view") });
  if (query.has("banner")) post("banner", { story: cardOf(tales.find((s) => s.id === Number(query.get("banner") || 1))), what: query.get("what") || "score" });
  if (query.has("invite")) post("invite", { gang: board.get(6), by: "Fay Waters", seconds: 30, yes: "Y", no: "N" });
}
