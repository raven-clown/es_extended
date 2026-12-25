import { PHASE, left } from "./match.js";
import { clock, fill } from "./text.js";

// What the middle of the score bar says: { time, note, hot }
export function middle(match, now, L, hurry) {
  const seconds = left(match, now);
  const fight = match.phase === PHASE.fight;
  const hot = fight && !match.paused && seconds > 0 && seconds <= hurry;
  const round = match.deciding ? L.final_round : fill(L.round, Math.max(1, match.round));
  const notes = { [PHASE.base]: L.base_title, [PHASE.field]: L.field_title, [PHASE.final]: L.final_title, [PHASE.over]: L.final_title };
  return { time: hot ? seconds.toFixed(1) : clock(Math.ceil(seconds)), note: match.paused ? L.paused : (notes[match.phase] ?? round), hot };
}
