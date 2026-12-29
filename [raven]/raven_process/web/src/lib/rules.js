import { fill, short, span, list } from "./format.js";

const CARDS = 4;

// The cards of one side. What does not fit is told by the last one
export function cards(things, counts, sign = "") {
  const shown = things.length > CARDS ? things.slice(0, CARDS - 1) : things;
  const out = shown.map((thing, i) => ({ ...thing, text: counts[i] === null ? "" : `${sign}${short(counts[i] ?? 0)}` }));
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

export const total = (work) => (work.way === "hand" ? work.done + Math.max(work.can, work.running ? 1 : 0) : work.rounds);

// Where the ring starts and where it is when this round is over, from 0 to 1
export function sweep(work) {
  if (work.way === "hand") return work.running ? [0, 1] : [0, 0];
  const at = work.done / work.rounds;
  return work.running ? [at, (work.done + 1) / work.rounds] : [at, at];
}

export function tip(work, texts, stop) {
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
  return work.over ? `x${short(work.made[i] ?? 0)}` : `x${short(give.count * work.rounds)}${give.open ? "+" : ""}`;
}

// Everything about a furnace follows from when it was filled
export function furnace(row, now, recipes) {
  const [slot, recipeIndex, rounds, taken, duration, since] = row;
  const recipe = recipes[recipeIndex - 1] ?? null;
  const passed = now - since;
  const done = Math.min(rounds, Math.max(0, Math.floor(passed / duration)));
  const gone = !recipe;
  const over = gone || done >= rounds;
  const amount = (thing, n) => ({ ...thing, text: n > 0 ? `${short(thing.count * n)}${thing.open ? "+" : ""}` : "" });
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

export function emptyNote(recipe, bag, texts) {
  if (bag.can > 0) return fill(texts.furnace_free_note, bag.can, span(recipe.duration, texts));
  const lacks = recipe.takes.filter((thing, i) => (bag.takes[i] ?? 0) < thing.count);
  if (recipe.fuel && (bag.fuel ?? 0) < recipe.fuel.count) lacks.push(recipe.fuel);
  return fill(texts.furnace_needs, list(lacks.length ? lacks : recipe.takes));
}

export function bagLine(recipe, bag, texts) {
  const have = [...recipe.takes.map((thing, i) => ({ label: thing.label, count: bag.takes[i] })), ...recipe.gives.map((thing, i) => ({ label: thing.label, count: bag.gives[i] }))];
  if (recipe.fuel) have.splice(recipe.takes.length, 0, { label: recipe.fuel.label, count: bag.fuel });
  return fill(texts.furnace_bag, list(have));
}
