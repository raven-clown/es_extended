// Announcements, countdowns, the prompt and the progress bar. Each has its own stack, so none takes the room of another

import { createStack } from "./stack.js";

// How long a progress bar shows how it ended
const ENDED = 600;

export function createPanels(options = {}) {
  const { changed = () => {}, exitTime } = options;
  const clock = options.now || (() => performance.now());
  const later = options.setTimer || ((fn, ms) => setTimeout(fn, ms));
  const make = (rules, gone) => {
    const stack = createStack({ changed, exitTime, gone, now: options.now, setTimer: options.setTimer, clearTimer: options.clearTimer });
    stack.configure(rules);
    return stack;
  };

  const stacks = {
    announce: make({ max: 2, maxWaiting: 20, whenFull: "wait", group: true }, options.announceGone),
    // A countdown can not wait for room, its time runs anyway
    countdown: make({ max: 3, whenFull: "replace", group: false }),
    progress: make({ max: 1, whenFull: "replace", group: false }),
    prompt: make({ max: 1, whenFull: "replace", group: false }),
  };
  const counting = new Map();
  let serial = 0;
  let promptOn = 0;
  let bar = null;

  const push = (part, note, own) => {
    serial += 1;
    stacks[part].push(note, serial, own);
    return serial;
  };

  return {
    configure(next) {
      if (next?.announce?.max) stacks.announce.configure({ max: next.announce.max });
      if (next?.countdown?.max) stacks.countdown.configure({ max: next.countdown.max });
    },
    announce: (note) => stacks.announce.push({ ...note, id: `a${note.serial}` }, note.serial),
    countdown(note) {
      const full = { ...note, of: note.of || note.seconds, ends: clock() + note.seconds * 1000, duration: note.seconds * 1000, serial: serial + 1 };
      counting.set(note.id, push("countdown", full, true));
    },
    countdownStop(id) {
      if (!counting.has(id)) return;
      stacks.countdown.remove(counting.get(id));
      counting.delete(id);
    },
    prompt(note) {
      if (note) promptOn = push("prompt", { ...note, id: "prompt", duration: false }, true);
      else if (promptOn) {
        stacks.prompt.remove(promptOn);
        promptOn = 0;
      }
    },
    // The game says when it is over, the bar never ends by itself
    progress(note) {
      const full = { ...note, id: `p${note.serial}`, length: note.duration, duration: false, began: clock() };
      bar = { note: full, serial: push("progress", full, true) };
    },
    progressEnd(number, done) {
      if (!bar || bar.note.serial !== number) return;
      const mine = push("progress", { ...bar.note, done: !!done }, true);
      bar = null;
      later(() => stacks.progress.remove(mine), ENDED);
    },
    // Countdowns and progress go on while everything is hidden, only announcements wait
    pause: (value) => stacks.announce.pause(value),
    view: () => Object.entries(stacks).flatMap(([part, stack]) => stack.view().map((entry) => ({ part, entry }))),
  };
}
