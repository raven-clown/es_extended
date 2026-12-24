// pins, tension, dial and drill: ways into something that is locked

// The least a pin has to be lifted and the dial has to be turned, in parts of a pass. The server counts with the same
export const PIN_LOW = 0.35;
export const DIAL_LOW = 0.2;

// Lift every pin to the line and let go. Too far breaks the pick, too short only lets the pin fall
export function pins(note, play) {
  const [left, right, up] = note.keys;
  const half = note.zone / 200;
  let row = [];
  let at = 0;
  let lift = 0;
  let lifting = false;
  let broken = false;
  let clean = true;

  const go = (way) => {
    for (let i = at + way; i >= 0 && i < row.length; i += way) if (!row[i].set) return (at = i);
  };

  return {
    next(fresh) {
      if (fresh) {
        row = Array.from({ length: note.length }, () => ({ need: PIN_LOW + play.random() * (0.85 - PIN_LOW), set: false }));
        at = 0;
        clean = true;
      }
      lift = 0;
      lifting = false;
      broken = false;
    },
    tick(ms) {
      if (!lifting) return;
      lift += (ms * play.speed()) / note.pass;
      if (lift <= row[at].need + half) return;
      broken = true;
      clean = false;
      lifting = false;
      play.miss();
    },
    press(key) {
      if (key === up) lifting = true;
      else if (!lifting) go(key === left ? -1 : key === right ? 1 : 0);
    },
    release(key) {
      if (key !== up || !lifting) return;
      lifting = false;
      const good = lift >= row[at].need - half;
      lift = 0;
      if (!good) return;
      row[at].set = true;
      if (row.every((pin) => pin.set)) return play.hit(clean);
      play.step();
      const next = row.findIndex((pin, i) => i > at && !pin.set);
      at = next < 0 ? row.findIndex((pin) => !pin.set) : next;
    },
    view: () => ({ row: row.map((pin) => ({ ...pin })), at, lift, lifting, broken, half, ready: lifting && lift >= row[at].need - half }),
  };
}

// The pick finds the angle, the key turns the lock. It only turns all the way with the pick in the right place
export function tension(note, play) {
  const [key] = note.keys;
  const half = (note.zone / 100) * 90;
  let aim = 0;
  let goal = 0;
  let turn = 0;
  let strain = 0;
  let stuck = false;

  const reach = () => Math.max(0, Math.min(1, 1 - (Math.abs(aim - goal) - half) / 60));

  return {
    next(fresh) {
      turn = 0;
      strain = 0;
      stuck = false;
      if (!fresh) return;
      for (let i = 0; i < 20 && (i === 0 || Math.abs(goal - aim) < half + 12); i += 1) goal = (play.random() * 2 - 1) * (88 - half);
    },
    tick(ms) {
      const pace = (ms * play.speed()) / note.pass;
      const far = reach();
      stuck = false;
      if (!play.held(key)) turn = Math.max(0, turn - pace * 2.5);
      else if (turn + pace < far) turn += pace;
      else if (far >= 1) return play.hit();
      else {
        turn = Math.max(far, turn - pace * 2.5);
        stuck = true;
      }
      strain = Math.max(0, strain + (stuck ? ms : -ms));
      if (strain < note.slack) return;
      strain = note.slack;
      play.miss();
    },
    press() {},
    aim(degrees) {
      if (Number.isFinite(degrees)) aim = Math.max(-90, Math.min(90, degrees));
    },
    view: () => ({ aim, turn, stuck, strain: Math.min(1, strain / note.slack) }),
  };
}

const SCALE = 100;
const round = (value) => ((value % SCALE) + SCALE) % SCALE;
const between = (a, b) => round(a - b + SCALE / 2) - SCALE / 2;

// Turn the way that is shown and feel for the number. Turning back on it sets it, turning back elsewhere is a mistake
export function dial(note, play) {
  const [left, right] = note.keys;
  const half = note.zone / 2;
  let at = 0;
  // 1 turns it to the right, the numbers go down then
  let way = 1;
  let goal = 0;
  let found = [];
  let pace = 0;
  let clean = true;

  const aim = () => (goal = round(Math.round(at - way * SCALE * (DIAL_LOW + play.random() * 0.55))));
  const forth = () => (way > 0 ? right : left);

  return {
    next(fresh) {
      pace = 0;
      if (!fresh) return;
      found = [];
      clean = true;
      way = 1;
      aim();
    },
    tick(ms) {
      // Slow at first, so a short press moves it by a little
      pace = play.held(forth()) ? Math.min(1, pace + ms / 700) : 0;
      if (pace) at = round(at - (way * (0.15 + 0.85 * pace) * ms * play.speed() * SCALE) / note.pass);
    },
    press(key) {
      if (key !== left && key !== right) return;
      if (key === forth()) return;
      if (Math.abs(between(at, goal)) > half) {
        clean = false;
        return play.miss();
      }
      found.push(goal);
      if (found.length === note.length) return play.hit(clean);
      play.step();
      way = -way;
      pace = 0;
      aim();
    },
    // near is how loud the lock is on a place of the dial, for the trace of the scene
    view: () => ({ at, way, found: [...found], length: note.length, key: forth(), near: (place) => Math.max(0, 1 - Math.abs(between(place, goal)) / 7) }),
  };
}

// Drill through the plates. The bit gets hot and breaks when it is never given a rest
export function drill(note, play) {
  const [key] = note.keys;
  let hard = [];
  let depth = 0;
  let heat = 0;
  let clean = true;
  // The next bit is not pushed in by a key that is still held from the last one
  let fresh = true;

  const plate = () => Math.min(note.length - 1, Math.floor(depth * note.length));

  return {
    next(first) {
      if (first) {
        depth = 0;
        clean = true;
        hard = Array.from({ length: note.length }, () => 0.8 + play.random() * 0.6);
      }
      heat = 0;
      fresh = !play.held(key);
    },
    tick(ms) {
      fresh ||= !play.held(key);
      if (!fresh || !play.held(key)) {
        heat = Math.max(0, heat - ((note.drain / 100) * ms) / 1000);
        return;
      }
      depth = Math.min(1, depth + ms / note.hold);
      heat = Math.min(1, heat + ((note.power / 100) * hard[plate()] * note.speed * play.speed() * ms) / 1000);
      if (depth >= 1) return play.hit(clean);
      if (heat < 1) return;
      clean = false;
      play.miss();
    },
    press() {},
    view: () => ({ depth, heat, drilling: fresh && play.held(key), plate: plate(), plates: note.length }),
  };
}
