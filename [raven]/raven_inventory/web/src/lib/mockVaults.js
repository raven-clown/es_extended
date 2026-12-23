// A small vault server for looking at the page in a browser. Nothing of this runs in the game

import { keyOf } from "./items.js";

const now = Math.floor(Date.now() / 1000);
const open = { type: "blacklist", list: [] };
const block = { items: open, weapons: open, accounts: { type: "whitelist", list: ["black_money"] } };
const cash = (count) => [{ kind: "accounts", name: "money", label: "Cash", count, have: 1284500 }];

const thing = (name, label, count, extra = {}) => ({ name, label, count, type: "items", category: "items", ...extra });

const FAMILY_LEVELS = [
  { capacity: 2000, slots: 60, price: cash(200000) },
  { capacity: 4000, slots: 100, price: [...cash(500000), { kind: "items", name: "toolkit", label: "Toolkit", count: 5 }] },
  { capacity: 8000, slots: null, price: cash(1200000) },
];

const vaults = {
  "vault:mine": {
    label: "Personal vault", icon: "lucide:vault", capacity: 500, slots: null,
    items: [thing("bread", "Bread", 6), thing("water", "Water", 4), thing("phone", "Phone", 1), thing("lockpick", "Lockpick", 3, { category: "illegal" })],
    info: {
      mine: true, rights: { put: true, take: true, history: true, manage: true }, list: true, two: true, level: 0,
      start: { capacity: 500 }, rename: { least: 2, most: 24 },
      levels: [{ capacity: 750, price: cash(25000) }, { capacity: 1000, price: cash(60000) }, { capacity: 1500, price: cash(150000) }],
    },
  },
  "vault:family": {
    label: "Family vault", icon: "users", capacity: 2000, slots: 60,
    items: [
      thing("toolkit", "Toolkit", 12, { category: "work" }), thing("iron", "Iron", 140), thing("wood", "Wood", 320), thing("shirt_black", "Black shirt", 2, { category: "fashion" }),
      { name: "black_money", label: "Dirty money", count: 54000, type: "accounts", category: "accounts" },
      { name: "WEAPON_BAT", label: "Bat", count: 0, slot: 1, type: "weapon", category: "combat" },
    ],
    info: {
      name: "Wongsa house", mine: true, rights: { put: true, take: true, craft: true, history: true, manage: true }, list: true, two: true, level: 1,
      share: { offer: 31, most: 15, range: 5, default: 7 }, start: { capacity: 1000, slots: 40 }, levels: FAMILY_LEVELS, rename: { least: 2, most: 24 }, delete: true,
    },
  },
  "vault:friend": {
    label: "Family vault", icon: "users", capacity: 1000, slots: 6,
    items: [thing("bread", "Bread", 20), thing("water", "Water", 20), thing("iron", "Iron", 12), thing("wood", "Wood", 5), thing("phone", "Phone", 2), thing("lockpick", "Lockpick", 9)],
    info: {
      name: "Garage crew", owner: "Malee Srisuk", rights: { put: true, take: false, history: true, manage: false }, list: true, two: true, level: 0,
      share: { offer: 15, most: 15, range: 5, default: 7 }, start: { capacity: 1000, slots: 6 }, levels: FAMILY_LEVELS, rename: false, leave: true,
    },
  },
};

// ?vaults=bare is a vault of a server that turned everything off
vaults["vault:bare"] = {
  label: "Family vault", icon: "users", capacity: 1000, slots: null,
  items: [thing("bread", "Bread", 20), thing("iron", "Iron", 12), thing("wood", "Wood", 5)],
  info: { mine: true, rights: { put: true, take: true }, crafting: false, list: true, level: 0, start: { capacity: 1000 }, rename: false, leave: false, delete: false },
};
const LISTED = ["vault:mine", "vault:family", "vault:friend"];
const FULL = "vault:friend";

const people = {
  owner: "Somchai Jaidee",
  rows: [
    { n: 1, name: "Malee Srisuk", rights: 31 },
    { n: 2, name: "Niran Kaewdee", rights: 7 },
    { n: 3, name: "Anan Boonmee", rights: 1 },
    { n: 4, name: "Kanya Thongdee", rights: 20 },
  ],
};

const moved = [["wood", "Wood", 40], ["iron", "Iron", 12], ["black_money", "Dirty money", 5000, "accounts"], ["WEAPON_BAT", "Bat", 1, "weapon"], ["toolkit", "Toolkit", 2], ["bread", "Bread", 6]];
const lines = Array.from({ length: 75 }, (_, i) => {
  const [name, label, amount, kind = "items"] = moved[(i * 5) % moved.length];
  return { n: 400 - i, at: now - i * 2900 - 240, who: (i % 4) + 1, act: kind === "items" && i % 4 === 1 ? 3 : i % 3 === 0 ? 2 : 1, kind, name, label, amount };
});
const names = [[1, "Somchai Jaidee"], [2, "Malee Srisuk"], [3, "Niran Kaewdee"], [4, ""]];

const shown = [null, null];
let bag = [];

const titleOf = (v) => `${v.info.name || v.label}  ${v.items.filter((i) => i.type === "items").reduce((sum, i) => sum + i.count, 0)}${v.capacity ? ` / ${v.capacity}` : ""}`.toUpperCase();

export function mockBox(id) {
  const v = vaults[id];
  return { id, items: v.items.map((i) => ({ ...i })), block, title: titleOf(v), label: v.label, icon: v.icon, slots: v.slots, part: true, all: id !== "vault:bare", info: v.info };
}

export function mockPicker() {
  return {
    id: "vault:list",
    names: { least: 2, most: 24 },
    rows: LISTED.map((id) => [id, vaults[id]]).map(([id, v]) => ({
      id, full: id === FULL || undefined, icon: v.icon, label: v.label, name: v.info.name, owner: v.info.owner, level: v.info.level, capacity: v.capacity, slots: v.slots,
      used: v.items.reduce((sum, i) => sum + (i.type === "items" ? i.count : 0), 0), slotsUsed: v.items.filter((i) => i.type !== "accounts").length,
    })),
    new: [
      { key: "personal", label: "Personal vault", icon: "lucide:vault", capacity: 500, count: 1, most: 2, price: cash(50000) },
      { key: "family", label: "Family vault", icon: "users", capacity: 1000, slots: 40, count: 1, most: 1, price: cash(250000) },
    ],
  };
}

export function mockShown(ids, items) {
  shown[0] = ids[0] || null;
  shown[1] = ids[1] || null;
  bag = items.map((i) => ({ ...i }));
}

const listOf = (id) => (id === "bag" ? bag : vaults[id].items);
const same = (a, b) => a.name === b.name && a.type === b.type;

function shift(from, to, want, amount) {
  const source = listOf(from), target = listOf(to);
  const at = source.findIndex((i) => same(i, want));
  if (at < 0) return;
  const have = source[at];
  const n = have.type === "weapon" ? have.count : Math.min(amount, have.count);
  const there = target.find((i) => same(i, want));
  if (there && have.type !== "weapon") there.count += n;
  else target.push({ ...have, count: n });
  if (have.type === "weapon" || have.count <= n) source.splice(at, 1);
  else have.count -= n;
}

function patches(before) {
  const out = [];
  for (const [list, id] of [["items", "bag"], ["sec", shown[0]], ["sec2", shown[1]]]) {
    if (!id) continue;
    const next = listOf(id);
    const del = before[id].filter((i) => !next.some((x) => same(x, i))).map(keyOf);
    out.push({ action: "patch", list, set: next.map((i) => ({ ...i })), del });
    if (id !== "bag") out.push({ action: "title", slot: list === "sec" ? 1 : 2, title: titleOf(vaults[id]) });
  }
  return out;
}

function move(act, box, to, things) {
  const before = Object.fromEntries(["bag", ...shown].filter(Boolean).map((id) => [id, listOf(id).map((i) => ({ ...i }))]));
  const [from, target] = act === "put" ? ["bag", box] : [box, act === "pass" ? to : "bag"];
  for (const t of things) shift(from, target, t, t.amount);
  return patches(before);
}

export function mockVaults(name, body) {
  if (name === "action") {
    const i = body.item || {};
    return ["put", "take", "pass"].includes(body.action) && vaults[i.box] ? move(body.action, i.box, i.to, [{ ...i }]) : [];
  }
  if (name === "moveAll") return vaults[body.box] ? move(body.action, body.box, body.to, body.items.map((i) => ({ ...i, amount: i.count }))) : [];

  const { id, act, data = {} } = body;
  const slot = shown.indexOf(id) + 1;
  const v = vaults[id];
  const info = () => ({ action: "info", slot, info: { ...v.info }, label: v.label, slots: v.slots || false });
  if (act === "list") return [{ action: "picker", picker: mockPicker() }];
  if (act === "pick") {
    const next = LISTED[data.index - 1];
    shown[data.slot - 1] = next;
    return [{ action: "box", slot: data.slot, box: mockBox(next) }];
  }
  if (act === "close" && slot) {
    shown.splice(slot - 1, 1);
    shown.push(null);
    return [{ action: "unbox", slot }];
  }
  if (act === "history") {
    const all = lines.filter((l) => (!data.person || l.who === data.person) && (!data.act || l.act === data.act) && (!data.before || l.n < data.before));
    const first = !data.before && !data.person && !data.act;
    return [{ action: "page", slot, page: "history", data: { rows: all.slice(0, 30), names: first ? names : [], more: all.length > 30, first } }];
  }
  if (act === "rights") {
    const member = people.rows.find((p) => p.n === data.member);
    member.rights = data.on ? member.rights | data.right : member.rights & ~data.right;
  }
  if (act === "remove") people.rows = people.rows.filter((p) => p.n !== data.member);
  if (act === "share") people.rows.push({ n: people.rows.length + 10, name: `Player ${data.target}`, rights: 7 });
  if (["people", "rights", "remove", "share"].includes(act)) return [{ action: "page", slot, page: "people", data: JSON.parse(JSON.stringify(people)) }];
  if (act === "rename") {
    v.info.name = data.name || undefined;
    return [info()];
  }
  if (act === "upgrade") {
    v.info.level += 1;
    Object.assign(v, { capacity: v.info.levels[v.info.level - 1].capacity, slots: v.info.levels[v.info.level - 1].slots });
    return [info(), { action: "title", slot, title: titleOf(v) }];
  }
  return [];
}
