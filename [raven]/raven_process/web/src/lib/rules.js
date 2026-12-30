import { fill, short, span as time, list } from "./format.js";

const CARDS = 4;
const RATES = 5;

// 9-11, or 450+ when both do not fit on a card
export function count(thing, n = 1) {
  const least = short(thing.count * n);
  if (!thing.most) return least;
  const both = `${least}-${short(thing.most * n)}`;
  return both.length <= 5 ? both : `${least}+`;
}

export const odds = (thing) => (thing.chance ? `${thing.chance}%` : "?");

// The cards of one side. What does not fit is told by the last one
export function cards(things, texts) {
  const shown = things.length > CARDS ? things.slice(0, CARDS - 1) : things;
  const out = shown.map((thing, i) => ({ ...thing, text: texts[i] ?? "" }));
  if (shown.length < things.length) out.push({ label: `+${things.length - shown.length}`, more: true, text: "" });
  return out;
}

// A batch only pays at the end, so what is done already does not count as in the bag any more
export function left(work) {
  return work.takes.map((thing, i) => (work.held[i] ?? 0) - (work.way === "batch" && !work.over ? work.done * thing.count : 0));
}

// What came out so far. A batch has nothing in the bag before its end, so it shows what is sure
export function got(work) {
  const early = work.way === "batch" && !work.over;
  return work.gives.map((give, i) => (early ? (give.open ? null : work.done * give.count) : (work.made[i] ?? 0)));
}

// Before the work the cards show one round, then what is left and what came out
export function sides(work) {
  if (work.offer) {
    const takes = work.takes.map((thing, i) => ({ ...thing, dim: (work.held[i] ?? 0) < thing.count }));
    return { takes: cards(takes, takes.map((thing) => count(thing))), gives: cards(work.gives, work.gives.map((give) => count(give))) };
  }
  return { takes: cards(work.takes, left(work).map(short)), gives: cards(work.gives, got(work).map((n) => (n === null ? "" : `+${short(n)}`))) };
}

export const total = (work) => (work.way === "hand" ? work.done + Math.max(work.can, work.running ? 1 : 0) : work.rounds);

// Where the ring starts and where it is when this round is over, from 0 to 1
export function sweep(work) {
  if (work.offer) return [0, 0];
  if (work.way === "hand") return work.running ? [0, 1] : [0, 0];
  const at = work.done / work.rounds;
  return work.running ? [at, (work.done + 1) / work.rounds] : [at, at];
}

export const unit = (work, texts) => (work.can === 1 ? texts.offer_unit_one : texts.offer_unit);

function offer(work, texts) {
  if (work.can < 1) return { key: null, text: work.label, notes: [fill(texts.offer_needs, list(work.lacks.length ? work.lacks : work.takes))] };
  const rest = work.takes.map((thing, i) => ({ label: thing.label, count: (work.held[i] ?? 0) - work.can * thing.count })).filter((thing) => thing.count > 0);
  const each = time(work.duration, texts);
  const notes = work.way === "chain" ? [`${work.can} ${unit(work, texts)}`, fill(texts.offer_chain, each)] : [fill(texts.offer_time, each)];
  if (rest.length) notes.push(fill(texts.offer_rest, list(rest)));
  return { key: work.keys.use, text: work.label, notes };
}

export function tip(work, texts, stop) {
  if (work.offer) return offer(work, texts);
  if (work.over) return work.way === "hand" && work.can > 0 ? { key: work.keys.use, text: texts.hud_again } : null;
  if (work.way === "chain" && work.waiting) {
    const next = work.stations[work.station];
    const after = work.stations[work.station + 1];
    return { key: work.keys.use, text: after ? fill(texts.hud_next, next.label, work.rounds, after.label) : fill(texts.hud_last, next.label, work.rounds) };
  }
  if (!stop) return null;
  return { key: work.keys.stop, text: work.way === "batch" ? texts.hud_stop_batch : texts.hud_stop };
}

// What comes out of a chain: a promise while it runs, the real number once it is over
export function promise(work, i) {
  const give = work.gives[i];
  if (work.over) return `x${short(work.made[i] ?? 0)}`;
  return give.maybe || work.rounds < 1 ? "" : `x${count(give, work.rounds)}`;
}

// Which rates fit beside each other, with the chosen one among them. at counts from 1
export function span(n, at) {
  const from = Math.max(0, Math.min(at - 1 - Math.floor(RATES / 2), n - RATES));
  return Array.from({ length: Math.min(n, RATES) }, (_, i) => from + i);
}

// The recipes to choose from, with those that only differ in their rate together
export function products(own, recipes) {
  const out = [];
  for (const index of own) {
    const recipe = recipes[index - 1];
    let group = out.find((entry) => entry.product === recipe.product);
    if (!group) out.push((group = { product: recipe.product, list: [] }));
    group.list.push(recipe);
  }
  return out;
}

// Another product, with the rate of the same name when it has one
export function another(groups, recipe, way) {
  const at = groups.findIndex((group) => group.product === recipe.product);
  const { list: next } = groups[(at + way + groups.length) % groups.length];
  return next.find((entry) => entry.rate === recipe.rate) ?? next[0];
}

// Everything about a furnace follows from when it was filled
export function furnace(row, now, recipes) {
  const [slot, recipeIndex, rounds, taken, duration, since] = row;
  const recipe = recipes[recipeIndex - 1] ?? null;
  const passed = now - since;
  const done = Math.min(rounds, Math.max(0, Math.floor(passed / duration)));
  const gone = !recipe;
  const over = gone || done >= rounds;
  const amount = (thing, n) => ({ ...thing, text: thing.maybe ? odds(thing) : n > 0 ? count(thing, n) : "" });
  return {
    slot, recipe, rounds, done, gone, over,
    out: done - taken,
    part: over ? 1 : Math.min(1, Math.max(0, passed / (rounds * duration))),
    wait: Math.max(0, rounds * duration - passed),
    ago: Math.max(0, passed - rounds * duration),
    takes: recipe ? recipe.takes.map((thing) => amount(thing, rounds - done)) : [],
    gives: recipe ? recipe.gives.map((thing) => amount(thing, done - taken)) : [],
  };
}

// An empty furnace shows one round
export const round = (things) => things.map((thing) => ({ ...thing, text: thing.maybe ? odds(thing) : count(thing) }));

export function emptyNote(recipe, bag, texts) {
  if (bag.can > 0) return fill(texts.furnace_free_note, bag.can, time(recipe.duration, texts));
  const lacks = recipe.takes.filter((thing, i) => (bag.takes[i] ?? 0) < thing.count);
  if (recipe.fuel && (bag.fuel ?? 0) < recipe.fuel.count) lacks.push(recipe.fuel);
  return fill(texts.furnace_needs, list(lacks.length ? lacks : recipe.takes));
}

export function bagLine(recipe, bag, texts) {
  const have = recipe.takes.map((thing, i) => ({ label: thing.label, count: bag.takes[i] }));
  if (recipe.fuel) have.push({ label: recipe.fuel.label, count: bag.fuel });
  recipe.gives.forEach((thing, i) => {
    if (!have.some((entry) => entry.label === thing.label)) have.push({ label: thing.label, count: bag.gives[i] });
  });
  return fill(texts.furnace_bag, list(have));
}
