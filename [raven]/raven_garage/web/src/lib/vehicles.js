export function sc(s) {
  s = String(s ?? "");
  const bare = s.replace(/%[sd]/g, "");
  if (bare.length < 3 || bare !== bare.toUpperCase() || bare === bare.toLowerCase()) return s;
  const low = s.toLowerCase();
  return low.charAt(0).toUpperCase() + low.slice(1);
}

function same(a, b) {
  if (a === b) return true;
  if (!a || !b || typeof a !== "object" || typeof b !== "object") return false;
  const ka = Object.keys(a);
  if (ka.length !== Object.keys(b).length) return false;
  return ka.every((k) => same(a[k], b[k]));
}

export function reconcile(current, fresh, keyOf) {
  const old = new Map(current.map((v) => [keyOf(v), v]));
  return fresh.map((v) => {
    const prev = old.get(keyOf(v));
    if (!prev) return v;
    for (const k of Object.keys(prev)) if (!(k in v)) delete prev[k];
    for (const k of Object.keys(v)) if (!same(prev[k], v[k])) prev[k] = v[k];
    return prev;
  });
}

export function imageList(images, v) {
  const path = images?.path ?? "img/vehicles/";
  const ext = images?.ext ?? ".png";
  const list = [];
  const add = (name) => {
    const file = `${path}${name}${ext}`;
    if (name && !list.includes(file)) list.push(file);
  };
  for (const raw of [v.display, v.label]) {
    const name = String(raw || "").trim().replace(/\s+/g, "_");
    add(name.toLowerCase());
    add(name);
  }
  return list;
}

export function money(n) {
  return "$" + Number(n || 0).toLocaleString("en-US");
}

export function actionLabel(a, t) {
  if (a.id === "send") return sc(t.send).replace("%s", String(a.target));
  if (a.id === "rent") return sc(t.rent_out);
  return sc(t[a.id]);
}

export function actionPrice(a, t) {
  return a.price > 0 ? money(a.price) : sc(t.free);
}

export function showPrice(a) {
  return (a.id !== "rename" && a.id !== "rent") || a.price > 0;
}

export function actionsFor(v, kind, options) {
  const out = [];
  if (!v || !options) return out;
  const add = (id, price, value, target) => {
    if (price != null) out.push({ id, price, value, target });
  };

  if (v.no) return out;
  const renter = v.role === "renter" || v.role === "group";
  if (v.shell) {
    if (kind === "garage" && v.state === "here" && v.trunk) add("trunk", 0);
    return out;
  }
  if (!renter && v.rentUntil) return out;

  if (kind === "pound") {
    if (v.state !== "out" && v.state !== "impounded") return out;
    const retrieve = options.retrieve == null ? null : v.free ? 0 : options.retrieve;
    if (retrieve == null) return out;
    add("retrieve", retrieve);
    if (options.retrieve_repair != null) add("retrieve_repair", retrieve + options.retrieve_repair);
    for (const g of options.send || []) add("send", retrieve + g.fee, g.name, g.label);
    return out;
  }

  if (v.state === "here") {
    add("spawn", options.spawn);
    add("refuel", options.refuel);
    add("repair", options.repair);
    if (renter) return out;
    if (v.trunk) add("trunk", options.trunk);
    add("rename", options.rename);
    if (!v.expires && !v.noRent) add("rent", options.rent);
  } else if (v.state === "elsewhere" && !v.fixed && options.spawn != null && options.transfer != null) {
    add("spawn", options.spawn + options.transfer);
    if (!renter) add("rename", options.rename);
  }
  return out;
}

export function timeLeft(sec, t) {
  if (sec < 60) return t.under_minute;
  const d = Math.floor(sec / 86400), h = Math.floor((sec % 86400) / 3600), m = Math.floor((sec % 3600) / 60);
  if (d > 0) return t.days.replace("%d", d).replace("%d", h);
  if (h > 0) return t.hours.replace("%d", h).replace("%d", m);
  return t.minutes.replace("%d", m);
}

export function formatDate(unix) {
  const d = new Date(unix * 1000);
  const p = (n) => String(n).padStart(2, "0");
  return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
}

function groupBadge(v, t) {
  if (v.role !== "group" || !v.group) return null;
  let sub = "";
  if (v.with) sub = sc(t.with).replace("%s", v.with);
  else if (v.lent) sub = sc(t.lent_by).replace("%s", v.lent);
  return { kind: "group", text: v.group, sub };
}

const REFUSED = { right: "no_right", away: "away" };

export function refusedText(v, t) {
  return REFUSED[v.no] ? sc(t[REFUSED[v.no]]) : "";
}

export function groupsOf(list) {
  const out = new Map();
  for (const v of list) if (v.role === "group" && v.group) out.set(v.group, (out.get(v.group) || 0) + 1);
  return [...out].map(([name, count]) => ({ name, count })).sort((a, b) => a.name.localeCompare(b.name));
}

export function inTab(v, tab, favorites, ready) {
  if (tab === "fav") return favorites.has(v.plate);
  if (tab === "ready") return ready;
  if (tab === "mine") return v.role !== "group";
  if (tab.startsWith("group:")) return v.role === "group" && v.group === tab.slice(6);
  return true;
}

export function badgeOf(v, t, now, warn) {
  if (v.shell) return { kind: "expired", text: sc(t.expired), sub: sc(t.expired_hint), soon: true };
  const at = v.rentUntil || v.expires;
  if (!at) return groupBadge(v, t);
  const left = Math.max(0, at - now);
  let label = sc(v.rentUntil ? (v.role === "renter" ? t.rented : t.rented_out) : t.expires);
  if (v.rentUntil && v.other) label = sc(v.role === "renter" ? t.rented_from : t.rented_to).replace("%s", v.other);
  return { kind: v.rentUntil ? "rent" : "expires", text: label, sub: `${formatDate(at)}, ${(t.time_left || "%s left").replace("%s", timeLeft(left, t))}`, left: timeLeft(left, t), soon: left < warn };
}

export function chipOf(v, t) {
  if (v.shell) return { kind: "expired", text: sc(t.expired) };
  if (v.rentUntil) return { kind: "rented", text: sc(v.role === "renter" ? t.rented : t.rented_out).replace(/\s+until$/i, "") };
  if (v.expires) return { kind: "expires", text: sc(t.expires) };
  if (v.state === "here") return { kind: "stored", text: sc(t.here) };
  if (v.state === "elsewhere") return { kind: "elsewhere", text: sc(t.elsewhere) };
  if (v.state === "out") return { kind: "out", text: sc(t.out) };
  if (v.state === "impounded") return { kind: "impounded", text: sc(t.impounded) };
  return { kind: "other", text: sc(t[v.state] || v.state) };
}

export function sortVehicles(list, kind, options, favorites) {
  return list
    .map((v) => ({ v, fav: favorites.has(v.plate), ready: actionsFor(v, kind, options).length > 0 }))
    .sort((a, b) => {
      if (a.ready !== b.ready) return a.ready ? -1 : 1;
      if (a.fav !== b.fav) return a.fav ? -1 : 1;
      return String(a.v.name || a.v.label).localeCompare(String(b.v.name || b.v.label));
    })
    .map((x) => x.v);
}

export function garageText(v, t) {
  if (v.state === "out") return sc(t.out);
  if (v.state === "impounded") return sc(t.impounded);
  return String(v.parking || v.garage || sc(t.garage));
}

export function matches(v, q) {
  if (!q) return true;
  const hay = `${v.plate} ${v.name || ""} ${v.label || ""} ${v.display || ""} ${v.group || ""} ${v.with || ""}`.toLowerCase();
  return q
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean)
    .every((w) => hay.includes(w));
}
