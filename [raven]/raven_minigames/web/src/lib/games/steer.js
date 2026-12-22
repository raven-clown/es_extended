// weld, align and pressure: something moves on by itself and has to be kept where it belongs

const STEP = 8;

function steps(step) {
  let rest = 0;
  return {
    clear: () => (rest = 0),
    // Stops when step returns true
    run(ms) {
      for (rest += ms; rest >= STEP; rest -= STEP) if (step(STEP)) return;
    },
  };
}

// Follow the seam up and down. at and the seam are 0 at the top and 1 at the bottom
export function weld(note, play) {
  const [up, down] = note.keys;
  const half = note.zone / 200;
  let waves = [];
  let way = 0;
  let at = 0.5;
  let done = 0;
  let off = 0;

  const seam = (x) => 0.5 + waves.reduce((sum, [size, pace, shift]) => sum + size * (Math.sin(x * pace + shift) - Math.sin(shift)), 0);
  const inside = () => Math.abs(at - clamp(seam(way))) <= half;
  const clamp = (value) => Math.min(0.92, Math.max(0.08, value));

  const loop = steps((ms) => {
    const speed = note.speed * play.speed();
    way += (ms / 1000) * speed;
    at = Math.min(1, Math.max(0, at + ((play.held(down) ? 1 : 0) - (play.held(up) ? 1 : 0)) * 0.62 * speed * (ms / 1000)));
    if (inside()) {
      off = 0;
      done += ms / note.hold;
      if (done >= 1) {
        play.hit();
        return true;
      }
      return false;
    }
    off += ms;
    done = Math.max(0, done - ms / note.hold);
    if (off < note.slack) return false;
    play.miss();
    return true;
  });

  return {
    next(fresh) {
      if (fresh) {
        done = 0;
        way = 0;
        waves = [
          [0.24, 1.3 + play.random() * 0.5, play.random() * 6.28],
          [0.12, 2.4 + play.random() * 0.8, play.random() * 6.28],
        ];
      }
      off = 0;
      at = clamp(seam(way));
      loop.clear();
    },
    tick: loop.run,
    press() {},
    // The seam as far as it can be seen, from a little behind the torch
    view: () => ({
      at,
      half,
      done: Math.min(1, done),
      inside: inside(),
      off: Math.min(1, off / note.slack),
      line: Array.from({ length: 33 }, (_, i) => clamp(seam(way - 0.6 + (i / 32) * 3))),
    }),
  };
}

const turn = (degrees) => ((degrees % 360) + 540) % 360 - 180;

// Turn the needle onto the sector and keep it there until it locks
export function align(note, play) {
  const [left, right] = note.keys;
  const half = (note.zone / 100) * 60;
  let at = 0;
  let pace = 0;
  let goal = 90;
  let drift = 0;
  let done = 0;

  const loop = steps((ms) => {
    const s = (ms / 1000) * note.speed * play.speed();
    const push = (play.held(right) ? 1 : 0) - (play.held(left) ? 1 : 0);
    pace += (push * 620 - pace * 3.6) * s;
    at = turn(at + pace * s);
    goal = turn(goal + drift * s);
    done = Math.abs(turn(at - goal)) <= half ? done + ms / note.hold : Math.max(0, done - (2 * ms) / note.hold);
    if (done < 1) return false;
    play.hit(Math.abs(turn(at - goal)) <= half * (note.perfect / 100));
    return true;
  });

  return {
    next(fresh) {
      if (!fresh) return;
      goal = turn(at + (play.random() < 0.5 ? -1 : 1) * (70 + play.random() * 100));
      drift = (play.random() < 0.5 ? -1 : 1) * note.pull * (8 + play.random() * 10);
      pace = 0;
      done = 0;
      loop.clear();
    },
    tick: loop.run,
    press() {},
    view: () => ({ at, goal, half, done: Math.min(1, done), inside: Math.abs(turn(at - goal)) <= half }),
  };
}

const LOW = 0.35;

// Every tank fills up at its own pace. Let one off when it is high enough, none may burst
export function pressure(note, play) {
  const count = Math.min(note.length, note.keys.length);
  const keys = note.keys.slice(0, count);
  let tanks = [];
  let done = 0;
  let bad = -1;

  const pace = () => 0.13 + play.random() * 0.13;

  return {
    next(fresh) {
      if (fresh) {
        done = 0;
        tanks = keys.map((key) => ({ key, fill: 0.1 + play.random() * 0.35, pace: pace() }));
      } else if (bad >= 0 && tanks[bad].fill >= 1) tanks[bad].fill = 0.2;
      bad = -1;
    },
    tick(ms) {
      for (let i = 0; i < count; i += 1) {
        const tank = tanks[i];
        tank.fill = Math.min(1, tank.fill + (tank.pace * note.speed * play.speed() * ms) / 1000);
        if (tank.fill >= 1) {
          bad = i;
          return play.miss();
        }
      }
      done += ms / note.hold;
      if (done >= 1) play.hit();
    },
    press(key) {
      const i = keys.indexOf(key);
      if (i < 0) return;
      const tank = tanks[i];
      if (tank.fill < LOW) {
        bad = i;
        return play.miss();
      }
      tank.fill = Math.max(0, tank.fill - note.power / 100);
      tank.pace = pace();
      play.step();
    },
    view: () => ({ tanks: tanks.map((tank) => ({ ...tank })), low: LOW, bad, done: Math.min(1, done) }),
  };
}
