// A needle that falls to the side it leans to. at is -1 on the left, 0 in the middle, 1 on the right
const STEP = 8;
const FALL = 1.5;
const PUSH = 3.4;
const WIND = 1.1;
const BRAKE = 1.6;

export function balance(note, play) {
  const [left, right] = note.keys;
  const zone = note.zone / 100;
  let at = 0;
  let pace = 0;
  let wind = 0;
  let aim = 0;
  let turns = 0;
  let done = 0;
  let rest = 0;
  // Standing still is not balancing
  let touched = false;

  function step() {
    const s = STEP / 1000;
    turns -= STEP;
    if (turns <= 0) {
      turns = 400 + play.random() * 700;
      // Away from the middle, or to either side close to it
      const side = Math.abs(at) > 0.1 ? Math.sign(at) : play.random() < 0.5 ? -1 : 1;
      aim = side * (0.35 + play.random() * 0.65);
    }
    wind += (aim - wind) * s * 4;
    const push = (play.held(right) ? 1 : 0) - (play.held(left) ? 1 : 0);
    if (push) touched = true;
    const speed = note.speed * play.speed();
    pace += (at * FALL * note.pull + wind * WIND + push * PUSH - pace * BRAKE) * s * speed;
    at += pace * s * speed;
    if (touched) done = Math.max(0, done + (Math.abs(at) <= zone ? STEP : -STEP / 2) / note.hold);
  }

  return {
    next(fresh) {
      at = (play.random() < 0.5 ? -1 : 1) * zone * 0.4;
      pace = 0;
      wind = 0;
      turns = 0;
      rest = 0;
      touched = false;
      done = fresh ? 0 : done / 2;
    },
    tick(ms) {
      for (rest += ms; rest >= STEP; rest -= STEP) {
        step();
        if (done >= 1) return play.hit();
        if (Math.abs(at) >= 1) {
          at = Math.sign(at);
          return play.miss();
        }
      }
    },
    press() {},
    view: () => ({ at, zone, done: Math.min(1, done), inside: Math.abs(at) <= zone }),
  };
}
