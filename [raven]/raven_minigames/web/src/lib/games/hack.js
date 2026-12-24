// terminal, breach, signal and print: ways past something that thinks

function some(list, count, random) {
  const rest = [...list];
  const out = [];
  while (out.length < count && rest.length) out.push(...rest.splice(Math.min(rest.length - 1, Math.floor(random() * rest.length)), 1));
  return out;
}

// One of the words is right. Every other one tells how many of its letters are in the right place
export function terminal(note, play) {
  const [up, down, key] = note.keys;
  let words = [];
  let answer = "";
  let at = 0;
  let tried = [];

  const open = () => words.filter((word) => !tried.some((one) => one.word === word));
  const same = (word) => [...word].filter((letter, i) => letter === answer[i]).length;

  return {
    next(fresh) {
      if (!fresh) return;
      words = some(note.words, note.choices, play.random);
      answer = words[Math.min(words.length - 1, Math.floor(play.random() * words.length))];
      tried = [];
      at = Math.floor((words.length - 1) / 2);
    },
    tick() {},
    press(pressed) {
      const list = open();
      if (pressed === up) at = Math.max(0, at - 1);
      else if (pressed === down) at = Math.min(list.length - 1, at + 1);
      else if (pressed === key) {
        const word = list[at];
        if (word === answer) return play.hit(!tried.length);
        tried.push({ word, same: same(word) });
        at = Math.min(at, open().length - 1);
        play.miss();
      }
    },
    view: () => ({ words: open(), at, tried: [...tried] }),
  };
}

const CODES = ["7A", "1C", "E9", "55", "BD", "F0"];

// Take the wanted codes one after another, from a row and a column in turn. A place can only be taken once
export function breach(note, play) {
  const size = note.grid;
  const [up, left, down, right, key] = note.keys;
  const length = Math.min(note.length, size + 2);
  let codes = [];
  let wanted = [];
  let path = [];
  let at = 0;
  let clean = true;

  // The places that can be taken after a path: the first row, then the column of the last one, then its row
  function line(taken) {
    const last = taken.at(-1);
    const all = Array.from({ length: size }, (_, i) => (last === undefined ? i : taken.length % 2 ? i * size + (last % size) : Math.floor(last / size) * size + i));
    return all.filter((place) => !taken.includes(place));
  }

  function walk(taken) {
    if (taken.length === length) return taken;
    for (const place of some(line(taken), size, play.random)) {
      const whole = walk([...taken, place]);
      if (whole) return whole;
    }
    return null;
  }

  const possible = (taken) => taken.length === length || line(taken).some((place) => codes[place] === wanted[taken.length] && possible([...taken, place]));

  function take(place) {
    if (!line(path).includes(place)) return;
    at = place;
    // The right code can still lead nowhere
    if (codes[place] !== wanted[path.length] || !possible([...path, place])) {
      clean = false;
      return play.miss();
    }
    path.push(place);
    if (path.length === length) return play.hit(clean);
    play.step();
    at = line(path)[0];
  }

  return {
    next(fresh) {
      if (!fresh) return;
      codes = Array.from({ length: size * size }, () => CODES[Math.min(CODES.length - 1, Math.floor(play.random() * CODES.length))]);
      wanted = walk([]).map((place) => codes[place]);
      path = [];
      at = line(path)[0];
      clean = true;
    },
    tick() {},
    press(pressed) {
      if (pressed === key) return take(at);
      const back = pressed === up || pressed === left;
      if (!back && pressed !== down && pressed !== right) return;
      // Only along the line that is lit
      if ((pressed === up || pressed === down) !== (path.length % 2 === 1)) return;
      const list = line(path);
      at = list[Math.min(list.length - 1, Math.max(0, list.indexOf(at) + (back ? -1 : 1)))];
    },
    click: take,
    view: () => ({ size, codes, wanted, path: [...path], line: line(path), at, column: path.length % 2 === 1 }),
  };
}

const APART = 0.25;

// Bring one wave onto the other: how close its tops are, and how high they are
export function signal(note, play) {
  const [slower, faster, up, down] = note.keys;
  const half = note.zone / 200;
  const state = { pitch: 0.5, power: 0.5 };
  let base = { pitch: 0, power: 0 };
  let shift = 0;
  let clock = 0;
  let done = 0;
  let touched = false;

  const goal = (name) => Math.min(1, Math.max(0, base[name] + 0.03 * note.pull * Math.sin(clock / (name === "pitch" ? 1700 : 1300) + shift) - 0.03 * note.pull * Math.sin(shift)));
  const off = (name) => Math.abs(state[name] - goal(name));
  const inside = () => off("pitch") <= half && off("power") <= half;
  const place = (now) => {
    let to = now;
    for (let i = 0; i < 20 && Math.abs(to - now) < APART; i += 1) to = 0.12 + play.random() * 0.76;
    return to;
  };

  return {
    next(fresh) {
      if (!fresh) return;
      base = { pitch: place(state.pitch), power: place(state.power) };
      shift = play.random() * 6.28;
      clock = 0;
      done = 0;
      touched = false;
    },
    tick(ms) {
      clock += ms * note.speed * play.speed();
      const move = (name, more, less) => {
        const way = (play.held(more) ? 1 : 0) - (play.held(less) ? 1 : 0);
        touched ||= way !== 0;
        state[name] = Math.min(1, Math.max(0, state[name] + way * 0.00032 * ms));
      };
      move("pitch", faster, slower);
      move("power", up, down);
      done = touched && inside() ? done + ms / note.hold : Math.max(0, done - (2 * ms) / note.hold);
      if (done >= 1) play.hit();
    },
    press() {},
    view: () => ({
      ...state,
      goal: { pitch: goal("pitch"), power: goal("power") },
      inside: inside(),
      done: Math.min(1, done),
      match: Math.max(0, 1 - Math.max(0, off("pitch") + off("power") - half) * 1.1),
    }),
  };
}

// The least a slice is off, in parts of a pass. The server counts with the same
export const SLICE_LOW = 0.25;

// A picture in slices. Slide each one back, letting go in the right place locks it
export function print(note, play) {
  const [left, right] = note.keys;
  const half = note.zone / 200;
  let slices = [];
  let at = 0;

  return {
    next(fresh) {
      if (!fresh) return;
      slices = Array.from({ length: note.length }, () => (play.random() < 0.5 ? -1 : 1) * (SLICE_LOW + play.random() * (0.8 - SLICE_LOW)));
      at = 0;
    },
    tick(ms) {
      const way = (play.held(right) ? 1 : 0) - (play.held(left) ? 1 : 0);
      if (way) slices[at] = Math.min(1, Math.max(-1, slices[at] + (way * ms * play.speed()) / note.pass));
    },
    press() {},
    release(key) {
      if ((key !== left && key !== right) || play.held(left) || play.held(right) || Math.abs(slices[at]) > half) return;
      slices[at] = 0;
      at += 1;
      if (at === slices.length) return play.hit();
      play.step();
    },
    view: () => ({ slices: [...slices], at, near: at < slices.length && Math.abs(slices[at]) <= half }),
  };
}
