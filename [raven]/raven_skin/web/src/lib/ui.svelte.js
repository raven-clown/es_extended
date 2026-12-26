import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { differs, lockAt, lockIndex, lockOf, priceOf, staffPages, touched, withLock } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  name: "",
  mode: "shop",
  title: "",
  icon: "shirt",
  locale: {},
  currency: "$",
  idle: null,
  side: "right",
  pictures: null,
  search: true,
  parts: [],
  once: null,
  pay: {},
  cash: 0,
  bank: 0,
  way: "cash",
  skin: {},
  wanted: {},
  look: null,
  limits: {},
  palettes: { hair: [], makeup: [] },
  names: new Map(),
  locks: new Map(),
  showLocked: true,
  canLock: false,
  view: {},
  closet: null,
  rules: null,
  staff: null,
  tab: "shop",
  part: "",
  zone: "full",
  busy: "",
});

export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const say = (key, ...args) => fill(t(key), ...args);
export const money = (n) => `${ui.currency}${num(n)}`;
export const partName = (name) => ui.locale.parts?.[name] ?? name;
export const rowName = (key) => ui.locale.rows?.[key] ?? key;

const list = (value) => (Array.isArray(value) ? value : []);
const map = (value) => (value && !Array.isArray(value) ? value : {});

export const call = async (name, body = {}) => (await (inGame ? fetchNui(name, body) : mock.answer?.(name, body))) ?? { ok: false };

// One request at a time, so a second click never does something twice
export async function send(name, body = {}) {
  if (ui.busy) return { ok: false, busy: true };
  ui.busy = name;
  const answer = await call(name, body);
  ui.busy = "";
  return answer;
}

export const partNow = () => ui.parts.find((part) => part.name === ui.part) ?? ui.parts[0];
// The wardrobe and the copies start from what the character owns, what was tried on waits in the shop
const tried = () => (ui.tab === "closet" || ui.tab === "copy" ? {} : ui.wanted);

export const value = (key) => ui.look?.[key] ?? tried()[key] ?? ui.skin[key] ?? 0;
export const sexNow = () => value("sex");

export const changes = () => differs(ui.wanted, ui.skin);
export const changed = () => touched(ui.parts, changes());
export const total = () => priceOf(changed(), ui.once);

// The first thing that is tried on and not for this player
export function shut() {
  for (const part of changed()) {
    if (!part.piece) continue;
    const lock = lockOf(ui.locks, sexNow(), part.name, value(part.piece), part.colour ? value(part.colour) : 0);
    if (lock) return { part, lock };
  }
  return null;
}

// What the character wears on the screen follows what is picked. Fast clicks do not queue up, only the last one is shown
let onShow = {};
let showing = false;

async function sync() {
  if (showing) return;
  showing = true;
  for (;;) {
    const target = { ...ui.skin, ...tried(), ...ui.look };
    const next = differs(target, onShow);
    if (Object.keys(next).length === 0) break;
    onShow = { ...onShow, ...next };
    const answer = await call("try", { changes: next });
    if (!answer.ok) break;
    Object.assign(ui.limits, map(answer.limits));
    if (answer.pieces) setNames(answer.pieces);
    if ("sex" in next) fit();
  }
  showing = false;
}

// Another body has other pieces, a number it does not have would be a hole
function fit() {
  for (const part of ui.parts) {
    if (!part.piece || part.rows[0].how !== "piece" || value(part.piece) <= ui.limits[part.piece]) continue;
    ui.wanted[part.piece] = part.rows[0].min;
    if (part.colour) ui.wanted[part.colour] = 0;
  }
}

export function pick(next) {
  ui.look = null;
  for (const [key, one] of Object.entries(next)) {
    if (ui.skin[key] === one) delete ui.wanted[key];
    else ui.wanted[key] = one;
  }
  sync();
}

export function undo(part) {
  for (const row of part.rows) delete ui.wanted[row.key];
  sync();
}

export function undoAll() {
  ui.wanted = {};
  sync();
}

// An outfit on the character, without it being theirs. null goes back to what they had
export function preview(clothes) {
  ui.look = clothes;
  sync();
}

export function setTab(name) {
  if (ui.tab === name) return;
  ui.tab = name;
  ui.look = null;
  ui.zone = name === "closet" || name === "copy" ? "full" : (partNow()?.focus ?? "full");
  call("focus", { name: ui.zone });
  sync();
}

export function go(name) {
  const part = ui.parts.find((one) => one.name === name);
  if (!part) return;
  ui.part = name;
  ui.zone = part.focus;
  call("focus", { name: part.focus });
}

function setNames(rows) {
  ui.names = new Map(list(rows).map(([part, number, name]) => [`${part} ${number}`, name]));
}
export const nameOf = (part, number) => ui.names.get(`${part} ${number}`) ?? "";

const closetOf = (raw) => (raw ? { slots: raw.slots ?? 0, list: list(raw.list).map((row) => ({ ...row, clothes: map(row.clothes) })) } : null);

export function load(msg) {
  const look = msg.look ?? {};
  const parts = list(msg.parts).map((part) => ({ ...part, rows: list(part.rows) }));
  onShow = { ...map(msg.skin) };
  Object.assign(ui, {
    name: msg.name,
    mode: msg.mode,
    title: msg.title ?? "",
    icon: msg.icon ?? "shirt",
    locale: msg.locale ?? {},
    currency: msg.currency ?? "$",
    idle: msg.idle ?? null,
    side: look.side ?? "right",
    pictures: msg.pictures?.path ? msg.pictures : null,
    search: msg.search !== false,
    parts,
    once: msg.once ?? null,
    pay: map(msg.pay),
    cash: msg.cash ?? 0,
    bank: msg.bank ?? 0,
    way: msg.pay?.cash && !(msg.pay?.bank && (msg.cash ?? 0) <= 0) ? "cash" : "bank",
    skin: { ...map(msg.skin) },
    wanted: {},
    look: null,
    limits: map(msg.limits),
    palettes: { hair: list(msg.palettes?.hair), makeup: list(msg.palettes?.makeup) },
    showLocked: msg.showLocked !== false,
    canLock: msg.canLock === true,
    view: map(msg.view),
    closet: closetOf(msg.closet),
    rules: msg.rules ?? null,
    staff: msg.staff ? { ...msg.staff, undo: 0, locks: list(msg.staff.locks), fixed: list(msg.staff.fixed), jobs: list(msg.staff.jobs), gangs: list(msg.staff.gangs), ranks: list(msg.staff.ranks) } : null,
    tab: msg.mode === "staff" ? staffPages({ canLock: msg.canLock, copy: msg.staff?.rights?.copy, target: msg.staff?.target }).first : msg.mode === "closet" ? "closet" : "shop",
    part: parts.find((part) => part.name === msg.first)?.name ?? parts[0]?.name ?? "",
    busy: "",
  });
  setLocks(msg);
  ui.zone = ui.mode === "closet" || ui.tab === "copy" ? "full" : (partNow()?.focus ?? "full");
  setNames(msg.pieces);
  const scale = Number(look.scale) || 1;
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, scale))));
}

export function setMoney(msg) {
  ui.cash = msg.cash ?? 0;
  ui.bank = msg.bank ?? 0;
}

// The server says what the character owns now, and that is also what is on show
export function setSkin(msg) {
  ui.skin = { ...map(msg.skin) };
  onShow = { ...ui.skin };
  ui.look = null;
  ui.wanted = differs(ui.mode === "staff" || ui.tab === "closet" ? {} : ui.wanted, ui.skin);
  Object.assign(ui.limits, map(msg.limits));
  if (msg.pieces) setNames(msg.pieces);
  sync();
}

export function setCloset(msg) {
  ui.closet = closetOf(msg.closet);
}

// Every lock that keeps this player out, ui.locks is the same sorted by part and number
let shutOut = [];

export function setLocks(msg) {
  shutOut = list(msg.locks);
  ui.locks = lockIndex(shutOut);
}

export function setLock(msg) {
  if (ui.staff) ui.staff.locks = withLock(ui.staff.locks, msg);
  else setLocks({ locks: withLock(shutOut, msg) });
}

// Outfits with a piece that is locked for this player
export function setMarks(msg) {
  const marks = new Map(list(msg.marks).map((mark) => [mark.id, mark.part]));
  for (const outfit of ui.closet?.list ?? []) outfit.shut = marks.get(outfit.id);
}

export function setUndo(msg) {
  if (ui.staff) ui.staff.undo = msg.left ?? 0;
}

export const lockThere = (...at) => lockAt(ui.staff?.locks ?? [], ...at);
export const lockFixed = (...at) => lockAt(ui.staff?.fixed ?? [], ...at);

export function pictureOf(part, number) {
  if (!ui.pictures || number < 0) return null;
  const folder = String(ui.pictures.path);
  return `${folder}${folder.endsWith("/") ? "" : "/"}${sexNow() === 1 ? "female" : "male"}/${part}/${number}${ui.pictures.ext ?? ".png"}`;
}

export function clip(text) {
  const box = document.createElement("textarea");
  box.value = text;
  box.style.cssText = "position:fixed;opacity:0";
  document.body.append(box);
  box.select();
  const done = document.execCommand("copy");
  box.remove();
  return done;
}
