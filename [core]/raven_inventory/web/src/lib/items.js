export const keyOf = (it) => `${String(it.type || "items").toLowerCase()}::${String(it.name).toLowerCase()}`;

export function patchList(list, set, del) {
  if (!Array.isArray(set)) set = [];
  if (!Array.isArray(del)) del = [];
  if (del.length) {
    const gone = new Set(del);
    for (let i = list.length - 1; i >= 0; i--) {
      if (gone.has(keyOf(list[i]))) list.splice(i, 1);
    }
  }
  if (!set.length) return;
  const at = new Map();
  list.forEach((it, i) => at.set(keyOf(it), i));
  for (const fresh of set) {
    const i = at.get(keyOf(fresh));
    if (i === undefined) {
      list.push(fresh);
      at.set(keyOf(fresh), list.length - 1);
      continue;
    }
    const current = list[i];
    for (const field in fresh) {
      if (current[field] !== fresh[field]) current[field] = fresh[field];
    }
  }
}

export function replaceList(list, fresh) {
  if (!Array.isArray(fresh)) fresh = [];
  const keep = new Set(fresh.map(keyOf));
  patchList(list, fresh, list.filter((it) => !keep.has(keyOf(it))).map(keyOf));
}

const lower = (v) => String(v || "").toLowerCase();

export function ruleAllows(rule, name) {
  if (!rule) return true;
  const listed = (rule.list || []).some((v) => lower(v) === lower(name));
  if (lower(rule.type) === "blacklist") return !listed;
  if (lower(rule.type) === "whitelist") return listed;
  return true;
}

export function actionAllowed(config, action, item) {
  const policy = config.actions?.[item.type || "items"];
  return ruleAllows(policy?.[action], item.name);
}

export function isBlocked(block, item) {
  if (!block) return false;
  const group = item.type === "weapon" ? "weapons" : item.type === "accounts" ? "accounts" : "items";
  const rule = block[group];
  if (!rule) return false;
  return !ruleAllows(rule, item.name);
}

export function hidesCount(config, item) {
  if (item.type === "weapon") return !!config.noAmmo?.[String(item.name).toUpperCase()];
  if (item.type === "items") return !!config.noCount?.[item.name];
  return false;
}

export function imageOf(config, overrides, item) {
  if (overrides[item.name]) return overrides[item.name];
  const ext = config.imageExt?.[item.name] || "png";
  return `${config.imagePath || "img/items"}/${item.name}.${ext}`;
}

export const FALLBACK_IMAGE = "img/items/unknow.svg";

export function formatCount(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n.toLocaleString("en-US") : "0";
}

function nameGroup(s) {
  if (/^[A-Za-z]/.test(s)) return 0;
  if (/^[0-9]/.test(s)) return 1;
  return 2;
}

export function sortItems(list, config, favorites) {
  const order = config.order || {};
  const tier = (c) => (order[c] ?? 999);
  return [...list].sort((a, b) => {
    const fa = favorites.has(keyOf(a)) ? 1 : 0;
    const fb = favorites.has(keyOf(b)) ? 1 : 0;
    if (fa !== fb) return fb - fa;
    const ta = tier(a.category), tb = tier(b.category);
    if (ta !== tb) return ta - tb;
    const na = String(a.label || a.name), nb = String(b.label || b.name);
    const ga = nameGroup(na), gb = nameGroup(nb);
    if (ga !== gb) return ga - gb;
    return na.localeCompare(nb, "en", { sensitivity: "base", numeric: true });
  });
}

export function matchesFilter(item, filter) {
  return !filter || filter === "all" || item.category === filter;
}

const group = (item) => (item.type === "weapon" ? "weapon" : item.type === "accounts" ? null : "items");

export function expiryOf(expiry, item) {
  const g = group(item);
  if (!g) return null;
  const name = g === "weapon" ? String(item.name).toUpperCase() : item.name;
  const at = expiry[g]?.[name];
  return typeof at === "number" ? at : null;
}

export function boundOf(bound, item) {
  const g = group(item);
  if (!g) return null;
  const name = g === "weapon" ? String(item.name).toUpperCase() : item.name;
  return bound[g]?.[name] || null;
}

export function timeLeft(sec) {
  if (sec < 60) return "<1m";
  const d = Math.floor(sec / 86400), h = Math.floor((sec % 86400) / 3600), m = Math.floor((sec % 3600) / 60);
  if (d > 0) return `${d}d ${h}h`;
  if (h > 0) return `${h}h ${m}m`;
  return `${m}m`;
}

export function formatDate(unix) {
  const t = new Date(unix * 1000);
  const p = (n) => String(n).padStart(2, "0");
  return `${p(t.getDate())}/${p(t.getMonth() + 1)}/${t.getFullYear()} ${p(t.getHours())}:${p(t.getMinutes())}`;
}

export function formatTime(sec) {
  const m = String(Math.floor(sec / 60)).padStart(2, "0");
  const s = String(sec % 60).padStart(2, "0");
  return `${m}:${s}`;
}
