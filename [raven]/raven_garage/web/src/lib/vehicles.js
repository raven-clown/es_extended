export const FALLBACK = "img/vehicle.svg";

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
    add(name);
    add(name.toLowerCase());
  }
  list.push(FALLBACK);
  return list;
}

export function money(n) {
  return "$" + Number(n || 0).toLocaleString("en-US");
}

export function actionsFor(v, kind, options) {
  const out = [];
  if (!v || !options) return out;
  const add = (id, price, value, target) => {
    if (price != null) out.push({ id, price, value, target });
  };

  const renter = v.role === "renter";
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
  } else if (v.state === "elsewhere" && options.spawn != null && options.transfer != null) {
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

export function badgeOf(v, t, now, warn) {
  if (v.shell) return { kind: "expired", text: t.expired, sub: t.expired_hint, soon: true };
  const at = v.rentUntil || v.expires;
  if (!at) return null;
  const left = Math.max(0, at - now);
  let label = v.rentUntil ? (v.role === "renter" ? t.rented : t.rented_out) : t.expires;
  if (v.rentUntil && v.other) label = (v.role === "renter" ? t.rented_from : t.rented_to).replace("%s", v.other);
  return { kind: v.rentUntil ? "rent" : "expires", text: label, sub: `${formatDate(at)} · ${timeLeft(left, t)}`, soon: left < warn };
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

export function stateText(v, t) {
  if (v.state === "elsewhere") return t.elsewhere;
  return t[v.state] || v.state;
}

export function garageText(v, t) {
  if (v.state === "out") return t.out;
  if (v.state === "impounded") return t.impounded;
  return String(v.garage || v.parking || t.garage).toUpperCase();
}
