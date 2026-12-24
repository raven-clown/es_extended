// pulse and stack: the right moment, again and again

export const MARK = 0.2;

// Beats come in from the right. Press while one is on the mark
export function pulse(note, play) {
  const half = note.zone / 200;
  let beats = [];
  let done = 0;
  let lastGood = false;

  const gap = () => note.gap * (1 + play.random() * 0.9);
  const add = (from) => beats.push({ id: Math.floor(play.random() * 1e9), at: from + gap(), good: false });

  return {
    next(fresh) {
      if (!fresh) return;
      done = 0;
      beats = [{ id: 0, at: 1, good: false }];
      for (let i = 1; i < note.length; i += 1) add(beats.at(-1).at);
    },
    tick(ms) {
      const way = (ms * play.speed()) / note.pass;
      for (const beat of beats) beat.at -= way;
      const late = beats.find((beat) => !beat.good && !beat.gone && beat.at < MARK - half);
      if (!late) {
        beats = beats.filter((beat) => beat.at > -0.1);
        return;
      }
      late.gone = true;
      lastGood = false;
      // Another one takes its place
      add(Math.max(1, beats.at(-1).at));
      play.miss();
    },
    press() {
      const beat = beats.find((one) => !one.good && !one.gone && Math.abs(one.at - MARK) <= half);
      if (!beat) {
        lastGood = false;
        return play.miss();
      }
      beat.good = true;
      lastGood = true;
      done += 1;
      if (done === note.length) play.hit();
      else play.step();
    },
    view: () => ({ beats: beats.map((beat) => ({ ...beat })), half, done, length: note.length, lastGood }),
  };
}

const START = 0.42;
const EDGE = 0.02;

// A block slides over the tower. Drop it, what hangs over is cut off
export function stack(note, play) {
  let tower = [];
  let at = 0;
  let way = 1;
  let wide = START;
  // What the last one lost, for the scene
  let cut = null;
  let cuts = 0;

  const top = () => tower.at(-1);
  const drop = (from, size, level, left) => (cut = { id: (cuts += 1), from, size, level, left });
  const lift = () => {
    way = tower.length % 2 ? 1 : -1;
    at = way > 0 ? 0 : 1 - wide;
  };

  return {
    next(fresh) {
      if (fresh) {
        wide = START;
        cut = null;
        tower = [{ from: (1 - START) / 2, size: START }];
      }
      lift();
    },
    tick(ms) {
      const room = 1 - wide;
      at += (way * ms * play.speed()) / note.pass;
      if (at > room) [at, way] = [Math.max(0, 2 * room - at), -1];
      else if (at < 0) [at, way] = [Math.min(room, -at), 1];
    },
    press() {
      const below = top();
      let from = Math.max(at, below.from);
      let size = Math.min(at + wide, below.from + below.size) - from;
      // Nearly exact loses nothing
      const exact = Math.abs(at - below.from) <= EDGE;
      if (exact) [from, size] = [below.from, below.size];
      else if (size < 0.015) {
        drop(at, wide, tower.length + 1, at < below.from);
        return play.miss();
      }
      if (exact) cut = null;
      else drop(at < below.from ? at : from + size, wide - size, tower.length + 1, at < below.from);
      wide = size;
      tower.push({ from, size, exact });
      if (tower.length > note.length) return play.hit(tower.slice(1).every((block) => block.exact));
      play.step();
      lift();
    },
    view: () => ({ tower: [...tower], at, wide, cut, length: note.length }),
  };
}
