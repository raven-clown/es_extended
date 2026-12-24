import { GAMES } from "./games/index.js";

// Counts rounds, mistakes and time. A game only says hit or miss.
// phase: ready, play, pause (between two rounds), over
export function createMatch(note, now, { random = Math.random, over = () => {}, sound = () => {} } = {}) {
  const begins = now + note.delay;
  let phase = "ready";
  let last = now;
  let resumes = 0;
  let round = 0;
  let misses = 0;
  let perfect = 0;
  let mark = "";
  let reason = null;
  const held = new Set();

  const speed = () => note.faster ** round;

  function end(why) {
    if (phase === "over") return;
    phase = "over";
    reason = why;
    over({ reason: why, perfect, misses });
  }

  const pause = (what) => {
    mark = what;
    phase = "pause";
    resumes = last + note.pause;
  };

  const game = GAMES[note.game](note, {
    random,
    speed,
    round: () => round,
    held: (key) => held.has(key),
    step: () => sound("step"),
    hit(best = false) {
      if (phase !== "play") return;
      round += 1;
      if (best) perfect += 1;
      pause(best ? "perfect" : "hit");
      if (round >= note.rounds) end("won");
      else sound(best ? "perfect" : "hit");
    },
    miss() {
      if (phase !== "play") return;
      misses += 1;
      pause("miss");
      if (misses > note.misses) end("lost");
      else sound("miss");
    },
  });
  game.next(true);

  return {
    // At most a tenth of a second at once, so a game that stood still does not jump
    tick(time) {
      if (phase === "over") return;
      const ms = Math.min(100, Math.max(0, time - last));
      last = time;
      if (note.time > 0 && time >= begins + note.time) return end("time");
      if (phase === "ready" && time >= begins) phase = "play";
      else if (phase === "pause" && time >= resumes) {
        const again = mark !== "miss";
        mark = "";
        phase = "play";
        game.next(again);
      } else if (phase === "play") game.tick(ms);
    },
    press(key) {
      if (!note.keys.includes(key) || held.has(key)) return;
      held.add(key);
      if (phase === "play") game.press(key);
    },
    release(key) {
      if (!held.delete(key)) return;
      if (phase === "play") game.release?.(key);
    },
    click(what) {
      if (phase === "play") game.click?.(what);
    },
    // The hand moves before the game begins as well
    aim(degrees) {
      if (phase !== "over") game.aim?.(degrees);
    },
    cancel: () => end("cancel"),
    view: () => ({ phase, mark, round, misses, perfect, reason, begins, held: [...held], ...game.view() }),
  };
}
