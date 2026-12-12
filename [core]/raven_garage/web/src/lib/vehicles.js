export const FALLBACK = "img/vehicle.svg";

const ORDER = { here: 0, elsewhere: 1, out: 2, impounded: 3 };
const POUND_ORDER = { impounded: 0, out: 1, here: 2, elsewhere: 2 };

export function imageList(images, v) {
  const path = images?.path ?? "img/vehicles/";
  const ext = images?.ext ?? ".png";
  const name = String(v.display || "");
  const list = [];
  if (name) {
    list.push(`${path}${name}${ext}`);
    if (name.toLowerCase() !== name) list.push(`${path}${name.toLowerCase()}${ext}`);
  }
  list.push(FALLBACK);
  return list;
}

export function money(n) {
  return "$" + Number(n || 0).toLocaleString("en-US");
}

export function sortVehicles(list, kind) {
  const order = kind === "pound" ? POUND_ORDER : ORDER;
  return [...list].sort((a, b) => {
    const d = (order[a.state] ?? 9) - (order[b.state] ?? 9);
    if (d !== 0) return d;
    return String(a.name || a.label).localeCompare(String(b.name || b.label));
  });
}

export function matches(v, query) {
  const q = query.trim().toLowerCase();
  if (!q) return true;
  return [v.plate, v.label, v.name, v.display].some((s) => String(s || "").toLowerCase().includes(q));
}

export function actionsFor(v, kind, options) {
  const out = [];
  if (!v || !options) return out;
  if (kind === "pound") {
    if ((v.state === "out" || v.state === "impounded") && options.retrieve != null) {
      out.push({ id: "retrieve", icon: "mdi:car-arrow-right", price: v.free ? 0 : options.retrieve, primary: true });
    }
    return out;
  }
  const here = v.state === "here";
  if (options.spawn != null && (here || (v.state === "elsewhere" && options.transfer != null))) {
    out.push({ id: "spawn", icon: "mdi:car-arrow-right", price: options.spawn + (here ? 0 : options.transfer), primary: true });
  }
  if (here && options.repair != null) out.push({ id: "repair", icon: "mdi:wrench", price: options.repair });
  if (here && options.refuel != null) out.push({ id: "refuel", icon: "mdi:gas-station", price: options.refuel });
  if (here && options.trunk != null) out.push({ id: "trunk", icon: "mdi:car-back", price: options.trunk });
  if (options.rename != null) out.push({ id: "rename", icon: "mdi:rename-outline", price: options.rename });
  return out;
}
