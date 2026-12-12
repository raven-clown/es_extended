export const FALLBACK = "img/vehicle.svg";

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
    if (v.trunk) add("trunk", options.trunk);
    add("rename", options.rename);
  } else if (v.state === "elsewhere" && options.spawn != null && options.transfer != null) {
    add("spawn", options.spawn + options.transfer);
    add("rename", options.rename);
  }
  return out;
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
