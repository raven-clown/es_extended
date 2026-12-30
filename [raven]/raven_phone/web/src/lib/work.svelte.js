import { ask, send } from "./nui.js";
import { can, complain, phone } from "./phone.svelte.js";
import { jobOk } from "./rules.js";
import { ALL, chosen, listOf } from "./work.js";

// ahead: how far the clock of the server is ahead of this one, in seconds. extra: rows of job scripts, null until they are known
export const work = $state({ rows: {}, quiet: 0, ahead: 0, known: false, extra: null });

export function forgetWork() {
  turn += 1;
  open = 0;
  Object.assign(work, { rows: {}, quiet: 0, ahead: 0, known: false, extra: null });
}

export function onWork({ rows, quiet, now }) {
  if (now === undefined || open) return;
  Object.assign(work, { rows: rows && !Array.isArray(rows) ? rows : {}, quiet: quiet || 0, ahead: now - Math.floor(Date.now() / 1000), known: true });
}
// While an answer is on its way what was clicked stays on the screen, the last answer has all of it
let open = 0;
let turn = 0;
async function tell(...args) {
  const mine = turn;
  open += 1;
  const { value, why } = await ask("desk", ...args);
  if (mine !== turn) return;
  open -= 1;
  if (why) complain(why);
  if (why && !open) return loadWork();
  if (!why && !open) onWork({ rows: value[0], quiet: value[1], now: value[2] });
}

// The services the player has a job for, on duty or not
export const myServices = () => phone.cfg.services.filter((s) => phone.job && Object.keys(s.jobs || {}).length && jobOk(s.jobs, phone.job));
export const worksHere = () => can("workNotices") && myServices().length > 0;

// Seconds since 1970 on this computer until when everything is quiet, 0 is not at all
export const breakEnds = () => (work.quiet && work.quiet - work.ahead > phone.now / 1000 ? work.quiet - work.ahead : 0);

export async function loadWork() {
  const mine = turn;
  const [{ value, why }, extra] = await Promise.all([ask("desk", "work"), send("workRows")]);
  if (mine !== turn) return;
  work.extra = listOf(extra?.groups).map((g) => ({ ...g, rows: listOf(g.rows) }));
  if (why) complain(why);
  else onWork({ rows: value[0], quiet: value[1], now: value[2] });
}

export function setRow(key, bits) {
  work.rows = { ...work.rows, [key]: bits & ALL };
  return tell("set", key, bits & ALL);
}
export const rowBits = (key) => chosen(work.rows, phone.cfg.work, key);

export function takeBreak(on) {
  work.quiet = on ? Math.floor(Date.now() / 1000) + work.ahead + 60 * (phone.cfg.work.quiet || 5000000) : 0;
  return tell("pause", on);
}
