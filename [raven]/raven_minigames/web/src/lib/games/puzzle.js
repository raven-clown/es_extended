// route, wires and targets: with the mouse, the first two with keys as well

function shuffle(list, random) {
  const out = [...list];
  for (let i = out.length - 1; i > 0; i -= 1) {
    const other = Math.min(i, Math.floor(random() * (i + 1)));
    [out[i], out[other]] = [out[other], out[i]];
  }
  return out;
}

// The open sides of a tile are bits: 1 up, 2 right, 4 down, 8 left
const SIDES = [
  [0, -1, 1, 4],
  [1, 0, 2, 8],
  [0, 1, 4, 1],
  [-1, 0, 8, 2],
];
const turned = (tile) => ((tile << 1) & 15) | (tile >> 3);

// Turn the tiles until the signal gets from the left side to the right side
export function route(note, play) {
  const size = note.grid;
  const [up, left, down, right, key] = note.keys;
  let tiles = [];
  let entry = 0;
  let exit = 0;
  let at = 0;
  // For the card: the tiles as they were and how often each was turned
  let drawn = [];
  let turns = [];

  const inside = (x, y) => x >= 0 && y >= 0 && x < size && y < size;

  // Goes to the right, with steps up and down in between
  function build() {
    tiles = new Array(size * size).fill(0);
    entry = Math.floor(play.random() * size);
    let y = Math.min(size - 1, entry);
    let from = 8;
    for (let x = 0; x < size; x += 1) {
      const goal = Math.min(size - 1, Math.floor(play.random() * size));
      while (y !== goal) {
        const way = goal > y ? 4 : 1;
        tiles[y * size + x] = from | way;
        y += goal > y ? 1 : -1;
        from = way === 4 ? 1 : 4;
      }
      tiles[y * size + x] = from | 2;
      from = 8;
    }
    exit = y;
    tiles = tiles.map((tile) => tile || (play.random() < 0.5 ? 5 : 3));
  }

  // The tiles the signal reaches, and whether it gets out
  function flow() {
    const lit = new Set();
    let [x, y, from] = [0, entry, 8];
    while (inside(x, y)) {
      const place = y * size + x;
      if (!(tiles[place] & from) || lit.has(place)) return { lit, out: false };
      lit.add(place);
      const side = SIDES.find((one) => one[2] === (tiles[place] & ~from));
      if (side[2] === 2 && x === size - 1) return { lit, out: y === exit };
      x += side[0];
      y += side[1];
      from = side[3];
    }
    return { lit, out: false };
  }

  function rotate(place) {
    tiles[place] = turned(tiles[place]);
    turns[place] += 1;
    if (flow().out) play.hit();
    else play.step();
  }

  return {
    next(fresh) {
      if (!fresh) return;
      build();
      do {
        for (let i = 0; i < tiles.length; i += 1) for (let n = Math.floor(play.random() * 4); n > 0; n -= 1) tiles[i] = turned(tiles[i]);
        if (flow().out) tiles[entry * size] = turned(tiles[entry * size]);
      } while (flow().out);
      at = entry * size;
      drawn = [...tiles];
      turns = tiles.map(() => 0);
    },
    tick() {},
    press(pressed) {
      const x = at % size;
      const y = Math.floor(at / size);
      if (pressed === key) rotate(at);
      else if (pressed === up && y > 0) at -= size;
      else if (pressed === down && y < size - 1) at += size;
      else if (pressed === left && x > 0) at -= 1;
      else if (pressed === right && x < size - 1) at += 1;
    },
    click(place) {
      if (!(place in tiles)) return;
      at = place;
      rotate(place);
    },
    view() {
      const { lit, out } = flow();
      return { tiles: [...tiles], lit, out, size, at, entry, exit, drawn, turns: [...turns] };
    },
  };
}

// Plug every wire into the end with the same colour and sign
export function wires(note, play) {
  const count = Math.min(note.length, note.keys.length);
  let left = [];
  let right = [];
  let joined = new Map();
  let at = 0;

  const free = () => left.find((wire) => !joined.has(wire));
  function join(end) {
    if (end === undefined || [...joined.values()].includes(end)) return;
    if (end !== at) return play.miss();
    joined.set(at, end);
    if (joined.size === count) return play.hit();
    at = free();
    play.step();
  }

  return {
    next(fresh) {
      if (!fresh) return;
      const kinds = shuffle([0, 1, 2, 3, 4, 5, 6, 7], play.random).slice(0, count);
      left = kinds;
      do right = shuffle(kinds, play.random);
      while (count > 1 && right.every((kind, i) => kind === left[i]));
      joined = new Map();
      at = left[0];
    },
    tick() {},
    press: (key) => join(right[note.keys.indexOf(key)]),
    click(what) {
      if (what?.side === "left" && !joined.has(what.kind)) at = what.kind;
      else if (what?.side === "right") join(what.kind);
    },
    view: () => ({ left, right, keys: note.keys.slice(0, count), joined: new Map(joined), at }),
  };
}

// Click every target before it is gone. A click next to it is a mistake
export function targets(note, play) {
  let at = null;
  let serial = 0;
  let done = 0;
  // The one before and whether it was hit, for the scene
  let last = null;

  function place() {
    serial += 1;
    let x;
    let y;
    for (let i = 0; i < 8; i += 1) {
      x = 0.1 + play.random() * 0.8;
      y = 0.14 + play.random() * 0.72;
      if (!at || Math.hypot(x - at.x, y - at.y) > 0.3) break;
    }
    at = { id: serial, x, y, left: 1 };
  }

  return {
    next(fresh) {
      if (fresh) done = 0;
      place();
    },
    tick(ms) {
      at.left -= (ms * play.speed()) / note.show;
      if (at.left > 0) return;
      last = { ...at, good: false };
      play.miss();
    },
    press() {},
    click(id) {
      if (id !== at.id) return play.miss();
      last = { ...at, good: true };
      done += 1;
      if (done === note.length) return play.hit();
      play.step();
      place();
    },
    view: () => ({ target: { ...at }, last, size: note.zone / 100, done, length: note.length }),
  };
}
