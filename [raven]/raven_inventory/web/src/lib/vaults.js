// Rules of the pages of a vault: history, people, prices. The server decides, this only shows what it would say
import { nameOf } from "./items.js";

export const RIGHTS = [
  { bit: 1, name: "put", icon: "drop" },
  { bit: 2, name: "take", icon: "lift" },
  { bit: 16, name: "craft", icon: "hammer" },
  { bit: 4, name: "history", icon: "clock" },
  { bit: 8, name: "manage", icon: "gear" },
];

const MANAGE = 8;

export const fill = (text, ...values) => values.reduce((out, v) => out.replace(/%[sd]/, () => String(v)), String(text ?? ""));

// The owner changes everyone, a manager only those who do not manage, and gives only what they have themselves
export function mayChange(info, member, bit) {
  if (!info?.share || !(info.share.offer & bit)) return false;
  if (info.mine) return true;
  if (!info.rights?.manage || member.rights & MANAGE || bit === MANAGE) return false;
  return !!(member.rights & bit) || !!info.rights[RIGHTS.find((r) => r.bit === bit)?.name];
}

export function mayRemove(info, member) {
  if (!info?.share || member.me) return false;
  return !!info.mine || (!!info.rights?.manage && !(member.rights & MANAGE));
}

// The pages a vault has for this player, in the order of the tabs
export function pagesOf(box) {
  const info = box?.info;
  if (!info) return [];
  const pages = [{ name: "items", icon: "grid" }];
  if (info.rights?.history) pages.push({ name: "history", icon: "clock" });
  if (info.share) pages.push({ name: "people", icon: "users" });
  if (info.levels?.length) pages.push({ name: "upgrade", icon: "chart" });
  if (info.rename || info.leave || info.delete) pages.push({ name: "settings", icon: "gear" });
  return pages.length > 1 ? pages : [];
}

export const pageOf = (box) => (pagesOf(box).some((p) => p.name === box.page) ? box.page : "items");

// What the player has of a price now. An account that is not in the bag keeps the number it came with
export function haveOf(items, entry) {
  let have = null;
  for (const item of items) {
    if (item.type !== entry.kind || ![item.name, nameOf(item)].some((name) => String(name).toLowerCase() === String(entry.name).toLowerCase())) continue;
    if (entry.kind === "weapon") return 1;
    have = (have || 0) + (Number(item.count) || 0);
  }
  if (have !== null) return have;
  return entry.kind === "accounts" ? Number(entry.have) || 0 : 0;
}

export const canPay = (items, price) => (price || []).every((entry) => haveOf(items, entry) >= entry.count);

// Letters as the server counts them
export const lettersOf = (text) => [...String(text || "").replace(/[\u0000-\u001f\u007f~^<>]/g, "").replace(/\s+/g, " ").trim()].length;

export function nameOk(text, rules) {
  const n = lettersOf(text);
  return n === 0 || (n >= (rules?.least ?? 2) && n <= (rules?.most ?? 24));
}

const midnight = (unix) => {
  const d = new Date(unix * 1000);
  d.setHours(0, 0, 0, 0);
  return d.getTime();
};

const two = (n) => String(n).padStart(2, "0");

export function dayOf(unix, now, t) {
  const days = Math.round((midnight(now) - midnight(unix)) / 86400000);
  if (days <= 0) return t.hist_today;
  if (days === 1) return t.hist_yesterday;
  const d = new Date(unix * 1000);
  return `${two(d.getDate())}/${two(d.getMonth() + 1)}/${d.getFullYear()}`;
}

export function clockOf(unix) {
  const d = new Date(unix * 1000);
  return `${two(d.getHours())}:${two(d.getMinutes())}`;
}

// The lines with a heading in front of each day
export function byDay(rows, now, t) {
  const out = [];
  for (const row of rows) {
    const day = dayOf(row.at, now, t);
    if (!out.length || out[out.length - 1].day !== day) out.push({ day, rows: [] });
    out[out.length - 1].rows.push(row);
  }
  return out;
}
