export function list(value) {
  return Array.isArray(value) ? value : [];
}

export function ownOf(held, id) {
  return Number(held?.[id]) || 0;
}

export function haveOf(thing, held, vault) {
  const own = ownOf(held, thing.id);
  return thing.kind === "weapon" ? own : own + ownOf(vault?.held, thing.id);
}

export function whyDenied(state, recipe, method) {
  const row = list(state?.denied).find((d) => d.recipe === recipe.index && (d.method === 0 || d.method === method.index));
  return row ? row.why : null;
}

export function vaultsOf(state, method) {
  const allowed = list(method?.vaults);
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

export function limitOf(state, method, passed = 0) {
  if (!method.limit) return null;
  const row = counterOf(state, method.limit.counter);
  const count = method.limit.count;
  let used = row?.points ?? 0;
  let wait = 0;
  if (row?.left) {
    wait = Math.max(0, row.left - passed);
    if (wait === 0) used = 0;
  }
  return { count, used, left: Math.max(0, count - used), wait: used >= count ? wait : 0 };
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
  for (const use of list(method.uses)) add(use.kind === "weapon" ? own : shared, use, use.count);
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

export function carriedOf(method, held) {
  return list(method.gives).some((give) => {
    if (give.kind !== "weapon" || give.chance != null || ownOf(held, give.id) < 1) return false;
    return !list(method.uses).some((use) => use.id === give.id);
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
  const limit = limitOf(ctx.state, method, ctx.passed);
  if (limit && limit.left === 0) return { kind: "limited", times: 0, wait: limit.wait };
  if (carriedOf(method, ctx.held)) return { kind: "carried", times: 0 };
  const vault = vaultsOf(ctx.state, method).find((v) => v.place === ctx.vault) ?? null;
  const short = shortOf(method, ctx.held, vault, options);
  if (short.length > 0) return { kind: "missing", times: 0, missing: short.length };
  const times = Math.min(timesOf(method, ctx.held, vault, options), method.most, limit ? limit.left : Infinity);
  return times > 0 ? { kind: "ready", times } : { kind: "missing", times: 0, missing: 1 };
}

const ORDER = ["ready", "missing", "carried", "limited", "locked", "off"];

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

export function titleOf(recipe, names) {
  return recipe.label || labelOf(recipe.methods[0].gives[0], names);
}

export function matches(recipe, names, query) {
  const q = String(query ?? "").trim().toLowerCase();
  if (!q) return true;
  if (titleOf(recipe, names).toLowerCase().includes(q)) return true;
  return recipe.methods.some((method) =>
    [...list(method.gives), ...list(method.uses)].some((thing) => labelOf(thing, names).toLowerCase().includes(q) || thing.name.toLowerCase().includes(q))
  );
}

export function picturesOf(thing, images) {
  if (!images || thing.kind === "account") return [];
  const lower = thing.name.toLowerCase();
  return [...new Set([`${images}/${thing.name}.png`, `${images}/${lower}.png`])];
}

export function recipePictures(recipe, images) {
  const own = recipe.image ? [/[/:]/.test(recipe.image) ? recipe.image : `${images}/${recipe.image}`] : [];
  return [...own, ...picturesOf(recipe.methods[0].gives[0], images)];
}
