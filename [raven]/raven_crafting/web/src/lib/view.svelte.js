import { amount, duration, fill, num, percent, span } from "./format.js";
import { boostRoom, coverOf, faceOf, guaranteeOf, haveOf, hoursOf, labelOf, limitOf, ownOf, statusOf, titleOf, vaultsOf } from "./rules.js";
import { chanceNow, ctx, t, ui, wordsFor } from "./state.svelte.js";

const KINDS = { failed: "error", protected: "warning" };

export function named(thing) {
  return thing.count > 1 ? `${labelOf(thing, ui.names)} x${num(thing.count)}` : labelOf(thing, ui.names);
}

export function viewOf(readRecipe, pick) {
  const recipe = $derived(readRecipe());
  const method = $derived(recipe.methods[pick().method - 1] ?? recipe.methods[0]);
  const vaults = $derived(method.uses.some((use) => use.kind === "item" || use.kind === "account") ? vaultsOf(ui.state, method) : []);
  const vault = $derived(vaults.find((v) => v.place === ui.vault) ?? null);
  const guarantee = $derived(guaranteeOf(ui.state, method));
  const limit = $derived(limitOf(ui.state, method, ctx().passed));
  const hours = $derived(hoursOf(ui.state, recipe, method, ctx().passed));
  const chance = $derived(chanceNow(method, pick().boost));
  const base = $derived(guarantee?.due ? 100 : (method.chance ?? null));
  const mine = (at) => (at && at.recipe === recipe.index && at.method === method.index ? at : null);
  const run = $derived(mine(ui.run));
  const result = $derived(mine(ui.result));
  const busy = $derived(!!ui.run);
  const status = $derived(statusOf(recipe, method, ctx(), pick()));
  const boosts = $derived(guarantee?.due || (base != null && base >= 100) ? [] : method.boost);
  const protects = $derived(guarantee?.due ? [] : method.protect);
  const methods = $derived(
    recipe.methods.map((m) => ({ name: m.index, label: m.label ?? fill(t("method"), m.index), dot: statusOf(recipe, m, ctx()).kind }))
  );
  const line = $derived.by(() => {
    if (result?.total) return { text: fill(t("done"), result.made, result.total - result.made), kind: result.made > 0 ? "success" : "error" };
    if (result) return { text: t(result.outcome), kind: KINDS[result.outcome] ?? "success" };
    if (ui.message) return ui.message;
    const about = [recipe.description, method.hint].filter(Boolean).join(" ");
    const standing = status.kind === "ready" && method.most > 1 ? fill(t("can_make"), status.times) : wordsFor(status);
    return { text: about || (run ? t("working") : standing), kind: "" };
  });
  const stats = $derived.by(() => {
    const out = [];
    if (method.chance !== 100 || method.boost.length > 0 || guarantee) out.push({ name: "chance", label: t("chance"), tone: guarantee?.due ? "sure" : "" });
    out.push({ name: "time", label: t("time"), text: duration(method.duration) });
    if (method.game) out.push({ name: "game", label: t("starts"), text: t("game") });
    if (limit) {
      const label = t({ job: "limit_job", server: "limit_server" }[limit.per] ?? "limit");
      if (limit.wait > 0) out.push({ name: "limit", label: t("again"), text: span(limit.wait), tone: "warn" });
      else out.push({ name: "limit", label, text: fill(t("limit_left"), num(limit.left), num(limit.count)), tone: limit.left === 0 ? "warn" : "" });
    }
    if (hours?.left != null) out.push({ name: "hours", label: t(hours.open ? "closes" : "opens"), text: span(hours.left), tone: hours.open ? "" : "warn" });
    return out;
  });

  function becomes(need) {
    const out = [];
    const list = (things) => things.map(named).join(", ");
    if (need.onSuccess) out.push(need.onSuccess.length ? fill(t("becomes"), list(need.onSuccess)) : t("used_up"));
    if (need.onFail) out.push(need.onFail.length ? fill(t("becomes_failed"), list(need.onFail)) : t("breaks"));
    return out.join(", ") || t("keeps");
  }

  const takes = $derived.by(() => {
    const times = busy ? 1 : pick().count;
    const uses = method.uses.map((use) => {
      const have = haveOf(use, ui.held, vault);
      const need = use.count * times;
      const stored = have > ownOf(ui.held, use.id);
      return { key: use.id, thing: use, need, have, lacking: have < need, note: fill(t(stored ? "have_vault" : "have"), amount(use, have)) };
    });
    const tools = method.needs.map((need) => {
      const have = ownOf(ui.held, need.id);
      const lacking = have < need.count;
      return { key: `tool:${need.id}`, thing: need, need: need.count, have, tool: true, lacking, note: lacking ? fill(t("have"), amount(need, have)) : becomes(need) };
    });
    return [...uses, ...tools];
  });

  $effect(() => {
    if (busy) return;
    const now = pick();
    method.boost.forEach((boost, i) => {
      const most = boosts.length === 0 ? 0 : Math.min(boost.most, Math.floor(ownOf(ui.held, boost.id) / boost.count));
      if ((now.boost[i + 1] || 0) > most) now.boost = { ...now.boost, [i + 1]: most };
    });
    const protect = protects[now.protect - 1];
    if (now.protect && (!protect || ownOf(ui.held, protect.id) < protect.count)) now.protect = 0;
  });

  return {
    get key() { return `${recipe.index}:${method.index}`; },
    get recipe() { return recipe; },
    get method() { return method; },
    get methods() { return methods; },
    get face() { return faceOf(recipe, method); },
    get title() { return titleOf(recipe, ui.names); },
    get vaults() { return vaults; },
    get vault() { return vault; },
    get guarantee() { return guarantee; },
    get chance() { return chance; },
    get base() { return base; },
    get run() { return run; },
    get result() { return result; },
    get busy() { return busy; },
    get status() { return status; },
    get line() { return line; },
    get stats() { return stats; },
    get takes() { return takes; },
    get boosts() { return boosts; },
    get protects() { return protects; },
    get gives() { return method.gives; },
    get extras() { return method.gives.slice(1); },
    get back() { return method.onFail; },
    cover: (of) => coverOf(method, ui.held, of),
    boosted: (i) => pick().boost[i + 1] || 0,
    room: (i) => (busy ? 0 : Math.min(boostRoom(method, i, pick()), Math.floor(ownOf(ui.held, method.boost[i].id) / method.boost[i].count))),
    boost: (i, times) => (pick().boost = { ...pick().boost, [i + 1]: times }),
    boostNote: (boost) => fill(t("boost_each"), percent(boost.chance), num(ownOf(ui.held, boost.id))),
    isProtected: (i) => pick().protect === i + 1,
    canProtect: (i) => !busy && ownOf(ui.held, method.protect[i].id) >= method.protect[i].count,
    protect: (i) => (pick().protect = pick().protect === i + 1 ? 0 : i + 1),
    protectNote: (protect) => fill(t(protect.savesUses ? "protect_all" : "protect_tools"), num(ownOf(ui.held, protect.id))),
  };
}
