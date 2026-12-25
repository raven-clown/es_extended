import { clock, fill, num } from "./format.js";

// Everything the screen says at one moment. gone is how many seconds passed since the game sent the view

const left = (seconds, gone) => Math.max(0, Math.ceil(seconds - gone));

function usual(view, gone, config) {
  const L = config.locale;
  const list = [];
  const add = (key, wait, title, note, more) => {
    const missing = left(wait, gone);
    list.push({ key, wait: missing, title, note: missing > 0 ? fill(L.again, { time: clock(missing) }) : note, ...more });
  };
  if (view.canCall && view.medics) add("call", view.call, view.called ? L.call_again : L.call, L.call_note);
  if (view.members > 0) add("gang", view.ring, L.gang, fill(L.gang_note, { n: num(view.members) }));
  if (view.move) add("move", view.moveIn, L.move, L.move_note);
  if (view.giveup !== false) {
    const note = config.giveup > 0 ? fill(L.giveup_note, { money: config.currency + num(config.giveup) }) : L.giveup_free;
    add("leave", view.giveup, L.giveup, note, { danger: true });
  }
  return list;
}

function ofMode(view, gone, config, team) {
  const L = config.locale;
  const { mode } = view;
  const list = [];
  for (const action of mode.actions) {
    const { kind } = action;
    if (!action.on || (kind === "respawn" && mode.lives === 0)) continue;
    const wait = left(action.wait - view.since, gone);
    let note = action.note;
    if (!note && action.count) note = fill(L.votes, { n: action.count[0], all: action.count[1] });
    if (!note && kind === "help" && team?.meters !== false && team?.meters !== undefined && mode.style !== "battle") note = fill(L.help_near, { n: num(team.meters) });
    if (!note && kind === "leave" && action.fee > 0) note = fill(L.leave_fee, { money: config.currency + num(action.fee) });
    if (!note && (kind !== "leave" || action.hold > 0)) note = L[`${kind}_note`];
    // The ring already counts down to the respawn
    if (wait > 0 && (kind !== "respawn" || mode.style !== "ring")) note = fill(L.again, { time: clock(wait) });
    list.push({ key: action.key, wait, title: action.label ?? L[kind], note, danger: kind === "leave", main: kind === "respawn" });
  }
  if (view.canCall && view.medics && mode.call && !list.some((card) => card.key === "call")) {
    const wait = left(view.call, gone);
    list.push({ key: "call", wait, title: view.called ? L.call_again : L.call, note: wait > 0 ? fill(L.again, { time: clock(wait) }) : L.call_note });
  }
  if (list.length && !list.some((card) => card.main) && !list[0].danger) list[0].main = true;
  return list;
}

export const cards = (view, gone, config, team) => (view.mode ? ofMode(view, gone, config, team) : usual(view, gone, config));

// The big time: counting down to getting up, or how long the player lies there when nothing ends it
export function big(view, gone) {
  if (view.left === false) return { down: false, seconds: Math.floor(view.since + gone) };
  return { down: true, seconds: left(view.left, gone) };
}

// The ring in the middle: until the respawn of the mode, or like big without one
export function ring(view, gone) {
  const action = view.mode.actions.find((entry) => entry.kind === "respawn" && entry.on);
  if (action && view.mode.lives !== 0) {
    const seconds = left(action.wait - view.since, gone);
    return { kind: seconds > 0 ? "until_back" : "ready", seconds, part: action.wait > 0 ? seconds / action.wait : 0 };
  }
  const time = big(view, gone);
  return { kind: time.down ? "until_up" : "waiting", seconds: time.seconds, part: time.down ? time.seconds / Math.max(1, view.since + view.left) : 0 };
}

// Where the medic stands on the line, 0 is next to the player and 1 the far end
export const along = (meters, most) => Math.max(0, Math.min(1, (Number(meters) || 0) / Math.max(1, most)));

export function side(view, near, locale) {
  if (near !== false && near !== undefined) return null;
  if (view.called) return locale.called;
  return view.medics ? locale.call_first : locale.no_medics;
}
