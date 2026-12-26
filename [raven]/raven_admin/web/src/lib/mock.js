const now = Math.floor(Date.now() / 1000);
const hex = (n) => n.toString(16).padStart(40, "a");

function face(a, b) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient></defs><rect width="96" height="96" fill="url(#g)"/><circle cx="48" cy="38" r="17" fill="rgba(255,255,255,.75)"/><path d="M14 96c4-22 18-32 34-32s30 10 34 32z" fill="rgba(255,255,255,.75)"/></svg>`;
  return `data:image/svg+xml;base64,${btoa(svg)}`;
}

const names = ["Somchai", "Napat", "Kittipong", "Ploy", "Arthit", "Mali", "Tanawat", "Pim", "Chaiwat", "Nok", "<img src=x onerror=alert(1)>"];
const pictures = [face("#0aaffb", "#1d2a6b"), null, face("#5fd68a", "#14463a"), face("#ff8a65", "#5a1f2b"), null, face("#b388ff", "#2c1a5c")];
const people = names.map((name, i) => ({
  id: i + 1,
  name,
  char: i === 10 ? "**bold** [link](http://x)" : `${name} Srisuk`,
  license: `license:${hex(i + 1)}`,
  staff: i === 0 ? "Owner" : i === 3 ? "Moderator" : null,
  avatar: pictures[i] ?? null,
}));

const me = { license: people[0].license, id: 1, role: "owner", label: "Owner", rank: 100, all: true, perms: [] };

const world = {
  weather: "EXTRASUNNY",
  hour: 14,
  minute: 25,
  freeze: false,
  blackout: false,
  types: ["EXTRASUNNY", "CLEAR", "NEUTRAL", "CLOUDS", "OVERCAST", "CLEARING", "RAIN", "THUNDER", "FOGGY", "SMOG", "SNOWLIGHT", "SNOW", "BLIZZARD", "XMAS", "HALLOWEEN"],
};

let tools = [];
const mockNow = Math.floor(Date.now() / 1000);
let mockRestart = { at: mockNow + 3 * 3600 + 125, kind: "auto", now: mockNow };
const reports = [
  { id: 41, license: "license:a1", name: "Somchai", text: "Stuck under the map near the hospital, cannot move at all.", created: mockNow - 240, online: 12 },
  { id: 42, license: "license:a2", name: "Mali", text: "Someone is shooting everyone at Legion Square for no reason, black car no plate.", created: mockNow - 90, online: 33, claimedBy: "Anon", mine: false },
  { id: 39, license: "license:a3", name: "Krit", text: "Lost my car after the restart.", created: mockNow - 7200, closed: mockNow - 6000, closedBy: "Anon", answer: "Returned it to the main garage." },
];
const frozen = new Set();
const buckets = {};
let garage = [
  { plate: "RVN 101", type: "car", stored: 1, parking: "legion", label: "Sultan" },
  { plate: "8KD 442", type: "car", stored: 0, pound: null, label: "Elegy Retro", expires_at: now + 86400 * 6 },
  { plate: "BIKE 77", type: "car", stored: 0, pound: "lspd", label: "Bati 801" },
  { plate: "EVT 900", type: "car", stored: 0, pound: null, label: "Zentorno", expires_at: now + 3600 * 5 },
];
const vault = {
  items: [
    { name: "bread", label: "Bread", count: 30 },
    { name: "gold", label: "Gold bar", count: 12 },
    { name: "repairkit", label: "Repair kit", count: 3 },
  ],
  accounts: [{ name: "black_money", label: "Dirty money", money: 54000 }],
  weapons: [{ name: "WEAPON_PISTOL", label: "Pistol", count: 2, ammo: 0 }],
};
const trunk = { items: [{ name: "water", label: "Water", count: 6 }], accounts: [], weapons: [] };

function edit(box, p) {
  const list = p.kind === "money" ? box.accounts : p.kind === "weapon" ? box.weapons : box.items;
  const field = p.kind === "money" ? "money" : "count";
  let row = list.find((x) => x.name === p.name);
  if (p.op === "set") {
    const have = row ? row[field] : 0;
    if (p.amount === have) return false;
    return edit(box, { ...p, op: p.amount > have ? "add" : "remove", amount: Math.abs(p.amount - have) });
  }
  if (p.op === "add") {
    if (!row) {
      row = { name: p.name, label: p.name, [field]: 0 };
      list.push(row);
    }
    row[field] += p.amount;
    return true;
  }
  if (!row || row[field] < p.amount) return false;
  row[field] -= p.amount;
  if (row[field] === 0) list.splice(list.indexOf(row), 1);
  return true;
}

let city = null;

const itemNames = [
  ["bread", "Bread"], ["water", "Water"], ["bandage", "Bandage"], ["phone", "Phone"], ["repairkit", "Repair kit"],
  ["medikit", "Medkit"], ["lockpick", "Lockpick"], ["radio", "Radio"], ["fishingrod", "Fishing rod"], ["fish", "Fish"],
  ["gold", "Gold bar"], ["diamond", "Diamond"], ["iron", "Iron"], ["wood", "Wood"], ["coffee", "Coffee"],
  ["sandwich", "Sandwich"], ["cigarette", "Cigarette"], ["lighter", "Lighter"], ["rope", "Rope"], ["tablet", "Tablet"],
  ["armor", "Body armor"], ["parachute", "Parachute"], ["handcuffs", "Handcuffs"], ["id_card", "ID card"],
];

export function mockOpen() {
  return {
    ok: true,
    me,
    roles: [
      { name: "owner", label: "Owner", rank: 100, all: true, perms: [] },
      { name: "head", label: "Head admin", rank: 80, perms: ["panel", "ban"] },
      { name: "admin", label: "Admin", rank: 60, perms: ["panel", "ban"] },
      { name: "mod", label: "Moderator", rank: 40, perms: ["panel", "kick"] },
      { name: "helper", label: "Helper", rank: 20, perms: ["panel", "warn"] },
    ],
    items: itemNames.map(([name, label]) => ({ name, label })).sort((a, b) => a.label.localeCompare(b.label)),
    weapons: [
      { name: "WEAPON_PISTOL", label: "Pistol", ammo: true },
      { name: "WEAPON_COMBATPISTOL", label: "Combat pistol", ammo: true },
      { name: "WEAPON_SMG", label: "SMG", ammo: true },
      { name: "WEAPON_CARBINERIFLE", label: "Carbine rifle", ammo: true },
      { name: "WEAPON_PUMPSHOTGUN", label: "Pump shotgun", ammo: true },
      { name: "WEAPON_KNIFE", label: "Knife", ammo: false },
      { name: "WEAPON_BAT", label: "Bat", ammo: false },
      { name: "WEAPON_FLASHLIGHT", label: "Flashlight", ammo: false },
    ],
    accounts: [
      { name: "bank", label: "Bank" },
      { name: "money", label: "Cash" },
      { name: "black_money", label: "Dirty money" },
    ],
    jobs: [
      { name: "unemployed", label: "Unemployed", grades: [{ grade: 0, label: "Unemployed" }] },
      { name: "police", label: "Police", grades: [{ grade: 0, label: "Cadet" }, { grade: 1, label: "Officer" }, { grade: 2, label: "Sergeant" }, { grade: 3, label: "Chief" }] },
      { name: "ambulance", label: "EMS", grades: [{ grade: 0, label: "Trainee" }, { grade: 1, label: "Medic" }, { grade: 2, label: "Doctor" }] },
      { name: "mechanic", label: "Mechanic", grades: [{ grade: 0, label: "Apprentice" }, { grade: 1, label: "Mechanic" }, { grade: 2, label: "Boss" }] },
    ],
    reasons: ["Cheating", "Random deathmatch", "Vehicle deathmatch", "Exploiting a bug", "Toxic behavior", "Breaking roleplay"],
    maxDays: 30,
    limits: { items: 1000, money: 10000000, ammo: 250, players: 64, vehicles: 5, days: 365, radius: 250, sweep: 300 },
    dimensions: [
      { name: "main", label: "Main", bucket: 0, count: 180 },
      { name: "event", label: "Event", bucket: 10, count: 4 },
      { name: "race", label: "Race track", bucket: 20, count: 2 },
    ],
    myBucket: 0,
    boxes: { vault: true, trunk: true, garage: true, city: true, clothes: true },
    images: null,
    world: { ...world },
    tools: [...tools],
    noclipKey: "HOME",
    announceSeconds: 10,
    counts: { online: 186, staff: 4, reports: 2 },
  };
}

const charStore = {};

function charState(identifier) {
  if (!charStore[identifier]) {
    charStore[identifier] = {
      job: "Police, Sergeant",
      jobName: "police",
      jobGrade: 2,
      accounts: [
        { name: "bank", label: "Bank", money: 125400 },
        { name: "black_money", label: "Dirty money", money: 0 },
        { name: "money", label: "Cash", money: 3250 },
      ],
      items: [
        { name: "bandage", label: "Bandage", count: 4 },
        { name: "bread", label: "Bread", count: 12 },
        { name: "phone", label: "Phone", count: 1 },
        { name: "water", label: "Water", count: 9 },
        { name: "lockpick", label: "Lockpick", count: 2 },
        { name: "radio", label: "Radio", count: 1 },
        { name: "gold", label: "Gold bar", count: 40 },
      ],
      weapons: [
        { name: "WEAPON_PISTOL", label: "Pistol", ammo: 48 },
        { name: "WEAPON_KNIFE", label: "Knife", ammo: 0 },
      ],
    };
  }
  return charStore[identifier];
}

function charView(identifier, live) {
  const s = charState(identifier);
  return {
    identifier,
    live,
    job: s.job,
    jobName: s.jobName,
    jobGrade: s.jobGrade,
    group: "user",
    accounts: s.accounts.map((a) => ({ ...a })),
    items: s.items.map((x) => ({ ...x })),
    weapons: s.weapons.map((x) => ({ ...x })),
    vehicles: garage.map((v) => ({ ...v })),
  };
}

function charEdit(p) {
  const s = charState(p.identifier);
  if (p.kind === "weapon") {
    const name = p.name.toUpperCase();
    const row = s.weapons.find((w) => w.name === name);
    if (p.op === "remove") {
      if (!row) return "missing";
      s.weapons.splice(s.weapons.indexOf(row), 1);
      return null;
    }
    if (p.op === "add") {
      if (row) row.ammo += p.amount;
      else s.weapons.push({ name, label: name, ammo: p.amount });
      return null;
    }
    if (!row) return "missing";
    if (row.ammo === p.amount) return "same";
    row.ammo = p.amount;
    return null;
  }
  return edit(s, p) ? null : "count";
}

function profile(license, identifier) {
  const p = people.find((x) => x.license === license) ?? people[1];
  const i = p.id;
  const online = i % 4 === 0 ? null : i;
  const first = `char1:${p.license.slice(8)}`;
  const which = identifier ?? first;
  return {
    ok: true,
    player: {
      license: p.license,
      name: p.name,
      first: now - 86400 * 40,
      last: now - 7200,
      playtime: 3600 * (30 + i * 7) + 1260,
      online,
      role: p.staff ? (i === 1 ? "owner" : "mod") : null,
      roleLabel: p.staff,
      self: p.license === me.license,
      canAct: p.license !== me.license,
      ids: [
        { kind: "license", value: p.license },
        { kind: "license2", value: `license2:${hex(i + 50)}` },
        { kind: "steam", value: `steam:11000010${String(i).padStart(7, "0")}` },
        { kind: "discord", value: `discord:31234567890123${String(i).padStart(4, "0")}` },
        { kind: "fivem", value: `fivem:${400000 + i}` },
        { kind: "xbl", value: null },
        { kind: "live", value: null },
      ],
      hwid: i === 2 ? 0 : 5,
      avatar: p.avatar,
      frozen: frozen.has(p.license),
      ping: online ? 38 + i * 3 : null,
      bucket: online ? buckets[p.license] ?? (i === 3 ? 10 : 0) : 0,
      dimension: (buckets[p.license] ?? (i === 3 ? 10 : 0)) === 10 ? "Event" : null,
    },
    chars: [
      { identifier: `char1:${p.license.slice(8)}`, char_name: p.char, last_seen: now - 120 },
      { identifier: `char2:${p.license.slice(8)}`, char_name: `${p.name} Two`, last_seen: now - 86400 * 3 },
    ],
    current: online ? first : null,
    char: charView(which, Boolean(online) && which === first),
    notes: [
      { id: 3, kind: "warn", text: "Random deathmatch at Legion square", by_name: "Somchai", created_at: now - 86400 * 2 },
      { id: 2, kind: "note", text: "Says the car was taken by a friend, check logs", by_name: "Ploy", created_at: now - 86400 * 9 },
    ],
    bans: [
      { id: 12, reason: "Using a mod menu", by_name: "Somchai", created_at: now - 86400 * 20, expires_at: now - 86400 * 13, revoked_at: null },
      { id: 31, reason: "Duping items", by_name: "Somchai", created_at: now - 86400, expires_at: now + 86400 * 6, revoked_at: null },
    ],
  };
}

const wait = (ms) => new Promise((r) => setTimeout(r, ms));
const post = (msg) => window.postMessage(msg, "*");

export async function mockCall(name, payload) {
  await wait(160);
  if (name === "online") {
    const f = (payload.filter || "").toLowerCase();
    const rows = people.filter((p) => !f || p.name.toLowerCase().includes(f) || String(p.id) === f);
    return { ok: true, total: rows.length, page: 1, pages: 1, rows: rows.map((p) => ({ ...p, avatar: p.avatar })) };
  }
  if (name === "search") {
    const f = (payload.text || "").toLowerCase();
    return {
      ok: true,
      rows: people
        .filter((p) => p.name.toLowerCase().startsWith(f.slice(0, 2)))
        .map((p) => ({ license: p.license, name: p.name, char: p.char, online: p.id % 4 === 0 ? null : p.id, last: now - p.id * 3600, staff: p.staff, avatar: p.avatar })),
    };
  }
  if (name === "profile") return profile(payload.license, payload.identifier);
  if (name === "charEdit") {
    const err = charEdit(payload);
    if (err) return { ok: false, error: err };
    return { ok: true, char: charView(payload.identifier, payload.identifier.startsWith("char1") && !payload.license.endsWith("4")) };
  }
  if (name === "money") {
    const s = charState(payload.identifier);
    const a = s.accounts.find((x) => x.name === payload.account);
    a.money = payload.mode === "add" ? a.money + payload.amount : payload.mode === "remove" ? Math.max(0, a.money - payload.amount) : payload.amount;
    return { ok: true, money: a.money };
  }
  if (name === "setJob") {
    const s = charState(payload.identifier);
    s.jobName = payload.job;
    s.jobGrade = payload.grade;
    s.job = `${payload.job}, ${payload.grade}`;
    return { ok: true };
  }
  if (name === "place") return { ok: true };
  if (name === "purge") {
    const result = {};
    if (payload.places.players) result.players = { online: 41, offline: 230, total: payload.kind === "weapon" ? 271 : 1840, skipped: 0 };
    if (payload.places.vaults) result.vaults = { stores: 88, total: payload.kind === "weapon" ? 120 : 9600 };
    if (payload.places.trunks) result.trunks = { stores: 12, total: payload.kind === "weapon" ? 14 : 310 };
    return { ok: true, result };
  }
  if (name === "staffList") {
    return {
      ok: true,
      rows: [
        { license: people[0].license, role: "owner", label: "Owner", rank: 100, name: "Somchai", online: 1, added: now - 86400 * 90, avatar: people[0].avatar },
        { license: people[5].license, role: "head", label: "Head admin", rank: 80, name: "Mali", online: 6, added: now - 86400 * 40, avatar: people[5].avatar },
        { license: people[3].license, role: "mod", label: "Moderator", rank: 40, name: "Ploy", online: null, added: now - 86400 * 12, avatar: people[3].avatar },
        { license: people[7].license, role: "helper", label: "Helper", rank: 20, name: "Pim", online: 8, added: now - 86400 * 3, avatar: null },
      ],
    };
  }
  if (name === "screenshot") {
    setTimeout(() => {
      const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720"><rect width="1280" height="720" fill="#1a2433"/><text x="640" y="370" fill="#8b93a4" font-size="40" text-anchor="middle" font-family="sans-serif">screenshot</text></svg>`;
      post({ action: "shot", license: payload.license, src: `data:image/svg+xml;base64,${btoa(svg)}` });
    }, 900);
    return { ok: true, pending: true };
  }
  if (name === "grant") {
    if (!payload.lines?.length) return { ok: false, error: "empty" };
    const off = payload.target === "list" ? (payload.licenses ?? []).length : 0;
    const n = payload.target === "all" ? 186 : payload.target === "list" ? payload.ids.length + off : 1;
    return { ok: true, given: n, failed: 0, offline: off };
  }
  if (name === "tool") {
    tools = payload.on ? [...new Set([...tools, payload.name])].sort() : tools.filter((x) => x !== payload.name);
    post({ action: "hud", tools, speed: 2 });
    return { ok: true, tools };
  }
  if (name === "world") {
    Object.assign(world, payload);
    return { ok: true, world: { ...world } };
  }
  if (name === "coords") return { ok: true, text: "vector4(215.76, -810.12, 30.73, 157.50)" };
  if (name === "announce") {
    post({ action: "announce", text: payload.text, by: "Somchai", seconds: 10 });
    return { ok: true };
  }
  if (name === "healAll" || name === "reviveAll") return { ok: true, given: 186 };
  if (name === "freeze") {
    if (payload.on) frozen.add(payload.license);
    else frozen.delete(payload.license);
    return { ok: true, frozen: payload.on };
  }
  if (name === "spectate") {
    const p = people.find((x) => x.license === payload.license);
    return { ok: true, id: p?.id ?? 2, coords: { x: 0, y: 0, z: 0 } };
  }
  if (name === "back") return { ok: false, error: "no_back" };
  if (name === "nearby") {
    const rows = people.slice(1, 9).map((p, i) => ({ id: p.id, name: p.name, license: p.license, dist: Math.round((3 + i * 7.3) * 10) / 10 }));
    return { ok: true, rows: rows.filter((r) => r.dist <= payload.radius) };
  }
  if (name === "group") {
    const n = payload.target === "list" ? payload.ids.length : payload.target === "near" ? 5 : 186;
    if (payload.op === "bucket") return { ok: true, done: n, skipped: 0 };
    return { ok: true, done: Math.max(0, n - 1), skipped: n > 0 ? 1 : 0 };
  }
  if (name === "bucket") {
    buckets[payload.license] = payload.bucket;
    return { ok: true, bucket: payload.bucket };
  }
  if (name === "checkModel") {
    if (payload.model === "nope") return { ok: false, error: "model" };
    return { ok: true, label: payload.model.charAt(0).toUpperCase() + payload.model.slice(1) };
  }
  if (name === "storage") return { ok: true, vaults: [{ id: `player:${payload.identifier}`, key: "player", ...vault }], trunk: true };
  if (name === "trunk") return { ok: true, trunk: { ...trunk, plate: payload.plate } };
  if (name === "storageEdit") {
    const box = payload.box === "vault" ? vault : trunk;
    if (!edit(box, payload)) return { ok: false, error: "count" };
    return payload.box === "vault" ? { ok: true, vaults: [{ id: payload.id, key: "player", ...vault }] } : { ok: true, trunk: { ...trunk, plate: payload.id } };
  }
  if (name === "vehicles") {
    const hit = payload.all ? garage.filter((v) => !v.stored && !v.pound) : garage.filter((v) => payload.plates.includes(v.plate));
    if (payload.all && hit.length === 0) return { ok: false, error: "nothing_lost" };
    if (payload.op === "store") hit.forEach((v) => Object.assign(v, { stored: 1, pound: null, parking: v.parking ?? "main" }));
    else if (payload.op === "impound") hit.forEach((v) => Object.assign(v, { stored: 0, pound: "admin" }));
    else garage = garage.filter((v) => !hit.includes(v));
    return { ok: true, done: hit.length, failed: 0 };
  }
  if (name === "vehicleMove") {
    if (payload.to === "0") return { ok: false, error: "no_recipient" };
    if (!payload.confirm) return { ok: true, to: /^\d+$/.test(payload.to) ? { name: "Mali Srisuk", id: Number(payload.to), identifier: "char1:9f2" } : { name: "Somchai Dee", identifier: payload.to }, count: payload.plates.length };
    garage = garage.filter((v) => !payload.plates.includes(v.plate));
    return { ok: true, done: payload.plates.length, failed: 0 };
  }
  if (name === "shots") {
    const now = Math.floor(Date.now() / 1000);
    return { ok: true, rows: [{ name: "a1.webp", time: now - 3600, by: "Anon" }, { name: "b2.webp", time: now - 86400 * 2, by: "Helper Joe" }] };
  }
  if (name === "shotView") return { ok: false, error: "gone_file" };
  if (name === "flags") {
    const now = Math.floor(Date.now() / 1000);
    return {
      ok: true,
      rows: [
        { id: 3, license: "license:a2", name: "Mali", online: 33, reason: "speed", detail: "38.4 m/s on foot", count: 4, first: now - 200, time: now - 40 },
        { id: 2, license: "license:a1", name: "Somchai", online: 12, reason: "explosion", detail: "type 7 scale 1, not allowed", count: 1, first: now - 900, time: now - 900 },
        { id: 1, license: "license:a3", name: "Krit", reason: "godmode", count: 1, first: now - 4000, time: now - 4000, handled: "Anon" },
      ],
      now,
    };
  }
  if (name === "flagHandled") return { ok: true };
  if (name === "restart") {
    const now = Math.floor(Date.now() / 1000);
    if (payload.op === "plan") mockRestart = { at: now + payload.minutes * 60, kind: "manual", by: "You", now };
    if (payload.op === "cancel") mockRestart = null;
    return { ok: true, plan: mockRestart ? { ...mockRestart, now } : null, times: ["06:00"] };
  }
  if (name === "duty") return { ok: true, since: payload.on ? Math.floor(Date.now() / 1000) : null, now: Math.floor(Date.now() / 1000) };
  if (name === "dutyHours") return { ok: true, days: payload.days, totals: { [people[0].license]: 3600 * 9 + 1200 }, on: { [people[0].license]: Math.floor(Date.now() / 1000) - 1800 } };
  if (name === "audit") {
    const base = Math.floor(Date.now() / 1000);
    const all = [
      { id: (base - 60) * 100000, time: base - 60, event: "ban", title: "Ban", message: "Cheating", by: { name: "Anon", license: people[0].license }, target: { name: "Krit", char: "Krit Wong", license: "license:a3" }, fields: [{ name: "Until", value: "permanent" }, { name: "Hardware IDs", value: "5" }] },
      { id: (base - 600) * 100000, time: base - 600, event: "vehicle_impound", title: "Impound vehicles", message: "2 done, 0 failed", by: { name: "Anon", license: people[0].license }, target: { name: "Mali", license: "license:a2" }, fields: [{ name: "Plates", value: "AB 123, CD 456" }] },
      { id: (base - 3600) * 100000, time: base - 3600, event: "money", title: "Money", message: "bank +5000", by: { name: "Helper Joe", license: "license:h1" }, target: { name: "Somchai", license: "license:a1" } },
    ];
    const q = (payload.q || "").toLowerCase();
    return { ok: true, rows: all.filter((r) => !q || r.title.toLowerCase().includes(q) || (r.message || "").toLowerCase().includes(q)), more: false };
  }
  if (name === "reports") {
    const now = Math.floor(Date.now() / 1000);
    const open = reports.filter((r) => !r.closed);
    return { ok: true, rows: payload.closed ? reports.filter((r) => r.closed) : open, open: open.length, now };
  }
  if (name === "reportClaim") {
    const r = reports.find((x) => x.id === payload.id);
    Object.assign(r, { claimedBy: "You", mine: true });
    return { ok: true };
  }
  if (name === "reportClose") {
    const r = reports.find((x) => x.id === payload.id);
    Object.assign(r, { closed: Math.floor(Date.now() / 1000), closedBy: "You", answer: payload.answer || null });
    return { ok: true };
  }
  if (name === "city" || name === "cityDo") {
    const now = Math.floor(Date.now() / 1000);
    if (!city) {
      city = {
        phone: { number: "0812345678" }, gang: { id: 12, tag: "OWL", name: "Night Owls", rank: "Lieutenant" }, duty: { week: 45000, since: now - 5400 }, shop: { points: 1250 },
        bank: { accounts: [{ number: 1000001, name: "Main account", balance: 184200 }, { number: 2000001, name: "Boat fund", balance: 25000 }, { number: 2000002, name: "A name that is longer than the room there is for it", balance: 1250000 }] },
        bills: { debt: 6200, open: [{ id: 805, by: "Ava Boon", agency: "ambulance", owed: 1200, reason: "Treatment", more: 0, created: now - 7200 }, { id: 798, by: "Mia Walker", agency: "police", owed: 5000, reason: "Speeding", more: 2, created: now - 86400 * 2 }, { id: 811, state: "asked", amount: 750, by: "Leo Grant", agency: "mechanic", owed: 0, reason: "Repair", more: 0, created: now - 600 }, { id: 790, state: "cancelling", amount: 300, by: "Mia Walker", agency: "police", owed: 0, reason: "Parking", more: 0, created: now - 86400 * 3 }] },
        police: { cuffed: true, jail: 840, wanted: "warrant", times: 7, jailed: 95, fines: 18500, owed: 5000, lines: [
          { id: 3, at: now - 86400 * 2, by: "Mia Walker", charges: 3, fine: 5000, minutes: 20, note: "Fled from a stop" },
          { id: 2, free: true, at: now - 86400 * 9, by: "Noah Reed", charges: 0, minutes: 5, note: "Good conduct" },
          { id: 1, at: now - 86400 * 9, by: "Noah Reed", charges: 1, fine: 1500, minutes: 15 }] },
        service: { left: 14, total: 25, reason: "Damaged the park" }, medic: { since: now - 95, called: true }, match: { code: "K7QF", running: true }, hold: { carried: true },
      };
    }
    if (name === "cityDo") {
      if (payload.act === "uncuff") delete city.police.cuffed;
      if (payload.act === "jail") city.police.jail = 0;
      if (payload.act === "service") city.service = {};
      if (payload.act === "match") city.match = {};
      if (payload.act === "hold") city.hold = {};
      if (payload.act === "bill") city.bills.open = city.bills.open.filter((b) => b.id !== payload.bill);
      if (payload.act === "bills") city.bills.open = city.bills.open.filter((b) => b.state === "cancelling");
      city.bills.debt = city.bills.open.reduce((n, b) => n + b.owed, 0);
    }
    return { ok: true, city: structuredClone(city) };
  }
  if (name === "history") {
    const now = Math.floor(Date.now() / 1000);
    return {
      ok: true,
      names: {
        name: [{ name: "Somchai", first: now - 86400 * 40, last: now - 600 }, { name: "xX_Som_Xx", first: now - 86400 * 120, last: now - 86400 * 41 }],
        char: [{ name: "Somchai Dee", first: now - 86400 * 120, last: now - 600 }],
      },
      links: [
        { license: "license:alt1", name: "SomAlt", last: now - 7200, shared: ["discord", "hwid"], hwid: 3, banned: true },
        { license: "license:alt2", name: "Friend PC", last: now - 86400 * 3, shared: ["hwid"], hwid: 1, online: 42 },
      ],
    };
  }
  if (name === "sweep") return payload.run ? { ok: true, store: 6, delete: 11, failed: 0, busy: 2 } : { ok: true, store: 6, delete: 11, busy: 2 };
  if (name === "lostVehicles") return { ok: true, done: 37, failed: 0 };
  if (name === "ban" && !payload.reason) return { ok: false, error: "reason" };
  if (name === "ban") return { ok: true, id: 40, hwid: 5 };
  return { ok: true };
}
