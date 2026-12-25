import { distance, fill, num } from "./format.js";

// Everything the screen says at one moment. gone is how many seconds passed since the game sent the view

const left = (seconds, gone) => Math.max(0, Math.ceil(seconds - gone));

const money = (config, fee) => (fee > 0 ? config.currency + num(fee) : undefined);

// time is how the seconds are written that are missing. Only one button is the one to press now, the first of these that can be pressed
function button(list, key, seconds, gone, title, more) {
  list.push({ key, wait: left(seconds, gone), title, time: "{time}", ...more });
}

function light(list, names) {
  const found = names.map((name) => list.find((entry) => entry.key === name)).find((entry) => entry && entry.wait === 0);
  if (found) found.main = true;
  return list;
}

function usual(view, gone, config) {
  const L = config.locale;
  const list = [];
  const medics = view.canCall && view.medics > 0;
  if (medics) button(list, "call", view.call, gone, L.call);
  if (view.members > 0) button(list, "gang", view.ring, gone, L.gang);
  if (view.move) button(list, "move", view.moveIn, gone, L.move);
  if (view.giveup !== false) button(list, "leave", view.giveup, gone, L.giveup, { time: L.again, note: money(config, config.giveup), danger: true });
  return light(list, medics ? (view.called ? [] : ["call"]) : ["gang"]);
}

function ofMode(view, gone, config, team) {
  const L = config.locale;
  const { mode } = view;
  const list = [];
  for (const action of mode.actions) {
    const { kind } = action;
    if (!action.on || (kind === "respawn" && mode.lives === 0)) continue;
    let { note } = action;
    if (!note && action.count) note = fill(L.votes, { n: action.count[0], all: action.count[1] });
    if (!note && kind === "help" && typeof team?.meters === "number") note = distance(team.meters, L).join("");
    if (!note && kind === "leave") note = money(config, action.fee);
    // The other looks have a line for it
    if (!note && kind === "respawn" && mode.style === "battle" && view.killer) note = lives(mode, L) ?? undefined;
    // The ring already counts down to the respawn
    const time = kind === "respawn" && mode.style === "ring" ? undefined : "{time}";
    button(list, action.key, action.wait - view.since, gone, action.label ?? L[kind], { time, note, danger: kind === "leave" });
  }
  if (view.canCall && view.medics > 0 && mode.call && !mode.actions.some((entry) => entry.key === "call")) button(list, "call", view.call, gone, L.call);
  // Leaving is on the right
  list.sort((a, b) => Number(a.danger ?? false) - Number(b.danger ?? false));
  const respawn = mode.actions.find((action) => action.kind === "respawn")?.key;
  return light(list, [respawn, ...list.filter((entry) => !entry.danger).map((entry) => entry.key)]);
}

export const buttons = (view, gone, config, team) => (view.mode ? ofMode(view, gone, config, team) : usual(view, gone, config));

// The time on the left: counting down to getting up, or how long the player lies there when nothing ends it
export function big(view, gone) {
  if (view.left === false) return { down: false, seconds: Math.floor(view.since + gone) };
  return { down: true, seconds: left(view.left, gone) };
}

// The ring of an event: until the respawn, or like big without one
export function ring(view, gone) {
  const action = view.mode.actions.find((entry) => entry.kind === "respawn" && entry.on);
  if (action && view.mode.lives !== 0) {
    const seconds = left(action.wait - view.since, gone);
    return { kind: seconds > 0 ? "until_back" : "ready", seconds, part: action.wait > 0 ? seconds / action.wait : 0 };
  }
  const time = big(view, gone);
  return { kind: time.down ? "until_up" : "waiting", seconds: time.seconds, part: time.down ? time.seconds / Math.max(1, view.since + view.left) : 0 };
}

export function lives(mode, locale) {
  if (mode.lives === undefined) return null;
  return mode.lives > 0 ? fill(locale.lives, { n: num(mode.lives) }) : locale.no_lives;
}

// Where the medic stands on the line, 0 is next to the player and 1 the far end
export const along = (meters, most) => Math.max(0, Math.min(1, (Number(meters) || 0) / Math.max(1, most)));

// The right side: how far the next medic is once they were called, before that how many are on duty. With the dispatch there is a line:
// the own place in it, who is coming, or that another medic is looked for
export function side(view, near, line) {
  if (!view.canCall) return { kind: null, value: 0 };
  // A medic who is somewhere without a way to the player has no distance
  if (view.called && line?.kind === "coming") return typeof line.b === "number" ? { kind: "near", value: line.b, name: line.a } : { kind: "coming", value: 0, name: line.a };
  if (view.called && line?.kind === "place") return { kind: "place", value: Number(line.a) || 1 };
  if (view.called && line?.kind === "again") return { kind: "again", value: 0 };
  if (view.called && typeof near === "number") return { kind: "near", value: near };
  return { kind: "duty", value: Number(view.medics) || 0 };
}
