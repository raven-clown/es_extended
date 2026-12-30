import { picturesOf as namesOf } from "./uses.js";

export function list(value) {
  return Array.isArray(value) ? value : [];
}

export function ownOf(held, id) {
  return Number(held?.[id]) || 0;
}

function storable(thing) {
  return thing.kind === "item" || thing.kind === "account";
}

export function haveOf(thing, held, vault) {
  const own = ownOf(held, thing.id);
  return storable(thing) ? own + ownOf(vault?.held, thing.id) : own;
}

export function layoutOf(table, count) {
  if (table?.layout && table.layout !== "auto") return table.layout;
  if (table?.hide?.recipes || count <= Number(table?.side ?? 3)) return "side";
  return count <= Number(table?.stage ?? 8) ? "stage" : "grid";
}

export function planOf(recipes, side = false) {
  const methods = recipes.flatMap((r) => r.methods);
  const extras = (m) => m.boost.length + m.protect.length;
  const rows = (n) => (n > 0 ? 48 + n * 52 : 0);
  const height = (m) =>
    (m.guarantee ? 30 : 0) + (m.gives.length > 1 || m.onFail.length > 0 ? 36 : 0) + rows(m.uses.length + m.needs.length) + (extras(m) > 0 ? 40 + extras(m) * 52 : 0);
  return {
    tabbed: recipes.some((r) => r.methods.length > 1),
    sockets: Math.min(3, Math.max(0, ...methods.map((m) => Math.max(m.boost.length, m.protect.length)))),
    flow: methods.some((m) => m.uses.length + m.needs.length + m.gives.length + m.onFail.length > 0),
    tall: side ? 330 + (recipes.length > 1 ? 88 : 0) + Math.max(0, ...recipes.map((r) => (r.methods.length > 1 ? 48 : 0) + Math.max(0, ...r.methods.map(height)))) : 0,
  };
}

export function coverOf(method, held, vault) {
  const uses = list(method.uses);
  return { have: uses.filter((use) => haveOf(use, held, vault) >= use.count).length, of: uses.length };
}

export function vaultKey(vault) {
  return vault ? `${vault.index}:${vault.key ?? vault.label}` : null;
}

export function groupsOf(vaults, method, held, query = "") {
  const q = query.trim().toLowerCase();
  const groups = new Map();
  for (const vault of vaults) {
    if (q && !`${vault.label} ${vault.group ?? ""}`.toLowerCase().includes(q)) continue;
    const name = vault.group ?? "";
    if (!groups.has(name)) groups.set(name, []);
    const empty = !list(method.uses).some((use) => storable(use) && ownOf(vault.held, use.id) > 0);
    groups.get(name).push({ vault, empty, cover: coverOf(method, held, vault) });
  }
  const best = (rows) => Math.max(...rows.map((r) => (r.empty ? -1 : r.cover.have)));
  return [...groups]
    .map(([name, rows]) => ({ name, rows: rows.sort((a, b) => a.empty - b.empty || b.cover.have - a.cover.have) }))
    .sort((a, b) => best(b.rows) - best(a.rows));
}

export function whyDenied(state, recipe, method) {
  const row = list(state?.denied).find((d) => d.recipe === recipe.index && (d.method === 0 || d.method === method.index));
  return row ? row.why : null;
}

export function vaultsOf(state, method) {
  if (!list(method?.uses).some(storable)) return [];
  const allowed = list(method.vaults);
  return list(state?.vaults).filter((v) => allowed.includes(v.index));
}

export function counterOf(state, counter) {
  return list(state?.counters).find((c) => c.counter === counter) ?? null;
}

export function setCounter(state, counter, points, left) {
  const row = counterOf(state, counter);
  if (row) Object.assign(row, { points, left });
  else state.counters = [...list(state.counters), { counter, points, left }];
}

export function guaranteeOf(state, method) {
  if (!method.guarantee) return null;
  const points = Math.min(method.guarantee.after, counterOf(state, method.guarantee.counter)?.points ?? 0);
  return { points, after: method.guarantee.after, left: method.guarantee.after - points, due: points >= method.guarantee.after };
}

function readLimit(state, limit, passed) {
  const row = counterOf(state, limit.counter);
  const never = row?.left < 0;
  const wait = row?.left > 0 ? Math.max(0, row.left - passed) : 0;
  const used = row?.left > 0 && wait === 0 ? 0 : (row?.points ?? 0);
  const left = Math.max(0, limit.count - used);
  return { count: limit.count, per: limit.per ?? "player", used, left, wait: left === 0 && !never ? wait : 0, over: left === 0 && never };
}

export function limitOf(state, method, passed = 0) {
  const rows = list(method.limits).map((limit) => readLimit(state, limit, passed));
  return rows.sort((a, b) => a.left - b.left || b.over - a.over || b.wait - a.wait)[0] ?? null;
}

export function hoursOf(state, recipe, method, passed = 0) {
  const rows = list(state?.hours)
    .filter((h) => (h.recipe === 0 && h.method === 0) || (h.recipe === recipe.index && h.method === method.index))
    .map((h) => {
      const left = h.left == null ? null : h.left - passed;
      return left != null && left <= 0 ? { open: !h.open, left: null, turned: true } : { open: h.open, left };
    });
  const shut = rows.filter((r) => !r.open);
  const from = shut.length > 0 ? shut : rows;
  if (from.length === 0) return null;
  const times = from.map((r) => r.left);
  if (shut.length > 0) {
    const known = shut.every((r) => r.left != null);
    return { open: false, left: known ? Math.max(...times) : null, ...(shut.some((r) => r.turned) && { turned: true }) };
  }
  const known = times.filter((n) => n != null);
  return { open: true, left: known.length > 0 ? Math.min(...known) : null };
}

export function chanceOf(method, boost, due) {
  if (due) return 100;
  if (method.chance == null) return null;
  const more = list(method.boost).reduce((sum, b, i) => sum + b.chance * (Number(boost?.[i + 1]) || 0), 0);
  return Math.min(100, method.chance + more);
}

function perRound(method, options) {
  const own = {};
  const shared = {};
  const add = (bag, thing, count) => (bag[thing.id] = (bag[thing.id] || 0) + count);
  for (const use of list(method.uses)) add(storable(use) ? shared : own, use, use.count);
  list(method.boost).forEach((boost, i) => {
    const times = Number(options.boost?.[i + 1]) || 0;
    if (times > 0) add(own, boost, boost.count * times);
  });
  const protect = list(method.protect)[(options.protect || 0) - 1];
  if (protect) add(own, protect, protect.count);
  for (const need of list(method.needs)) if (need.onSuccess) add(own, need, need.count);
  return { own, shared };
}

export function shortOf(method, held, vault, options = {}) {
  const out = [];
  for (const use of list(method.uses)) if (haveOf(use, held, vault) < use.count) out.push(use.id);
  for (const need of list(method.needs)) if (ownOf(held, need.id) < need.count) out.push(need.id);
  list(method.boost).forEach((boost, i) => {
    const times = Number(options.boost?.[i + 1]) || 0;
    if (ownOf(held, boost.id) < boost.count * times) out.push(boost.id);
  });
  const protect = list(method.protect)[(options.protect || 0) - 1];
  if (protect && ownOf(held, protect.id) < protect.count) out.push(protect.id);
  return [...new Set(out)];
}

export function timesOf(method, held, vault, options = {}) {
  if (shortOf(method, held, vault, options).length > 0) return 0;
  const { own, shared } = perRound(method, options);
  let times = Infinity;
  for (const id of new Set([...Object.keys(own), ...Object.keys(shared)])) {
    const mine = ownOf(held, id);
    const ownNeed = own[id] || 0;
    const sharedNeed = shared[id] || 0;
    if (ownNeed > 0) times = Math.min(times, Math.floor(mine / ownNeed));
    times = Math.min(times, Math.floor((mine + (sharedNeed > 0 ? ownOf(vault?.held, id) : 0)) / (ownNeed + sharedNeed)));
  }
  if (list(method.gives).some((g) => g.kind === "weapon")) times = Math.min(times, 1);
  return times;
}

export function carriedOf(method, held, options = {}, due = false) {
  const needs = list(method.needs);
  const ways = [["onSuccess", method.gives]];
  const chance = chanceOf(method, options.boost, due);
  const protect = list(method.protect)[(options.protect || 0) - 1];
  if (!due && (chance == null || chance < 100 || (method.game && !method.stops)) && !protect?.savesUses) ways.push([protect ? "" : "onFail", method.onFail]);
  return ways.some(([becomes, gives]) => {
    const taken = [...list(method.uses), ...needs.filter((need) => need[becomes])].map((thing) => thing.id);
    return [...list(gives), ...needs.flatMap((need) => list(need[becomes]))].some(
      (thing) => thing.kind === "weapon" && ownOf(held, thing.id) > 0 && !taken.includes(thing.id)
    );
  });
}

export function boostRoom(method, index, options) {
  const boost = list(method.boost)[index];
  if (!boost) return 0;
  const most = Number(boost.most) || 0;
  if (method.chance == null) return most;
  const others = chanceOf(method, { ...options.boost, [index + 1]: 0 }, false);
  return Math.min(most, Math.max(0, Math.ceil((100 - others) / boost.chance - 1e-9)));
}

export function statusOf(recipe, method, ctx, options = {}) {
  const denied = whyDenied(ctx.state, recipe, method);
  if (denied) return { kind: denied === "unavailable" ? "off" : "locked", times: 0 };
  const hours = hoursOf(ctx.state, recipe, method, ctx.passed);
  if (hours && !hours.open) return hours.left == null ? { kind: hours.turned ? "shut" : "gone", times: 0 } : { kind: "closed", times: 0, wait: hours.left };
  const limit = limitOf(ctx.state, method, ctx.passed);
  if (limit && limit.left === 0) return limit.over ? { kind: "over", times: 0 } : { kind: "limited", times: 0, wait: limit.wait };
  if (carriedOf(method, ctx.held, options, guaranteeOf(ctx.state, method)?.due)) return { kind: "carried", times: 0 };
  const vault = vaultsOf(ctx.state, method).find((v) => v.place === ctx.vault) ?? null;
  const short = shortOf(method, ctx.held, vault, options);
  if (short.length > 0) return { kind: "missing", times: 0, missing: short.length };
  const times = Math.min(timesOf(method, ctx.held, vault, options), method.most, limit ? limit.left : Infinity);
  return times > 0 ? { kind: "ready", times } : { kind: "missing", times: 0, missing: 1 };
}

const ORDER = ["ready", "missing", "carried", "limited", "closed", "shut", "over", "gone", "locked", "off"];

export function bestOf(recipe, ctx) {
  let best = null;
  for (const method of list(recipe.methods)) {
    const status = { ...statusOf(recipe, method, ctx), method: method.index };
    if (!best || ORDER.indexOf(status.kind) < ORDER.indexOf(best.kind)) best = status;
  }
  return best;
}

export function openTo(recipe, state) {
  return list(recipe.methods).some((method) => !whyDenied(state, recipe, method));
}

export function labelOf(thing, names) {
  return thing.label || names?.[thing.id] || thing.name;
}

export function faceOf(recipe, method = recipe.methods[0]) {
  return method.gives[0] ?? { id: `recipe:${recipe.name}`, kind: "recipe", name: recipe.name, label: recipe.label, count: 1 };
}

export function titleOf(recipe, names) {
  return recipe.label || labelOf(faceOf(recipe), names);
}

export function matches(recipe, names, query) {
  const q = String(query ?? "").trim().toLowerCase();
  if (!q) return true;
  if (titleOf(recipe, names).toLowerCase().includes(q)) return true;
  return recipe.methods.some((method) =>
    [...list(method.gives), ...list(method.uses)].some((thing) => labelOf(thing, names).toLowerCase().includes(q) || thing.name.toLowerCase().includes(q))
  );
}

export function picturesOf(thing, images, pieces) {
  if (!images || thing.kind === "account") return [];
  return [...new Set(namesOf(pieces, thing.name).flatMap((name) => [name, name.toLowerCase()]))].map((name) => `${images}/${name}.png`);
}

export function recipePictures(recipe, images, pieces) {
  const own = recipe.image ? [/[/:]/.test(recipe.image) ? recipe.image : `${images}/${recipe.image}`] : [];
  return [...own, ...picturesOf(faceOf(recipe), images, pieces)];
}
