// A square code of a short text: 25 fields wide, up to 26 letters, and it stays readable with a picture in the middle
export const SIZE = 25;
const DATA = 28;
const CHECK = 16;
const MIDDLE = [10, 14];
// Medium correction with the first mask, the way the standard writes it down
const FORMAT = 0b101010000010010;

const EXP = [];
const LOG = [];
for (let i = 0, x = 1; i < 255; i++) {
  EXP[i] = x;
  LOG[x] = i;
  x = x & 128 ? (x << 1) ^ 285 : x << 1;
}
const times = (a, b) => (a && b ? EXP[(LOG[a] + LOG[b]) % 255] : 0);

export function checkOf(data, count = CHECK) {
  let gen = [1];
  for (let i = 0; i < count; i++) gen = [...gen, 0].map((v, k) => v ^ times(gen[k - 1] || 0, EXP[i]));
  const rest = [...data, ...Array(count).fill(0)];
  for (let i = 0; i < data.length; i++) {
    const lead = rest[i];
    gen.forEach((g, k) => (rest[i + k] ^= times(g, lead)));
  }
  return rest.slice(data.length);
}

export function wordsOf(text) {
  const bytes = [...new TextEncoder().encode(text)];
  if (bytes.length > DATA - 2) throw new RangeError("too long for this code");
  const bits = [4, 4, bytes.length, 8, ...bytes.flatMap((b) => [b, 8]), 0, 4];
  let line = "";
  for (let i = 0; i < bits.length; i += 2) line += bits[i].toString(2).padStart(bits[i + 1], "0");
  const data = line.match(/.{8}/g).map((b) => parseInt(b, 2));
  for (let i = 0; data.length < DATA; i++) data.push(i % 2 ? 17 : 236);
  return [...data, ...checkOf(data)];
}

// Everything that is the same in each code: 1 dark, 0 light, null is for the text
export function frame() {
  const g = Array.from({ length: SIZE }, () => Array(SIZE).fill(null));
  const eye = (r, c) => {
    for (let y = -1; y < 8; y++)
      for (let x = -1; x < 8; x++) {
        if (g[r + y]?.[c + x] === undefined) continue;
        const ring = Math.max(Math.abs(y - 3), Math.abs(x - 3));
        g[r + y][c + x] = ring === 3 || ring < 2 ? 1 : 0;
      }
  };
  eye(0, 0);
  eye(0, SIZE - 7);
  eye(SIZE - 7, 0);
  for (let y = -2; y < 3; y++) for (let x = -2; x < 3; x++) g[18 + y][18 + x] = Math.max(Math.abs(y), Math.abs(x)) === 1 ? 0 : 1;
  for (let i = 8; i < SIZE - 8; i++) g[6][i] = g[i][6] = i % 2 ? 0 : 1;
  const bit = (i) => (FORMAT >> i) & 1;
  for (let i = 0; i < 15; i++) {
    g[i < 6 ? i : i < 8 ? i + 1 : SIZE - 15 + i][8] = bit(i);
    g[8][i < 8 ? SIZE - 1 - i : i === 8 ? 7 : 14 - i] = bit(i);
  }
  g[SIZE - 8][8] = 1;
  return g;
}

// The order the text runs in: two columns at a time, up and down
export function path(g) {
  const out = [];
  let up = true;
  for (let c = SIZE - 1; c > 0; c -= 2) {
    if (c === 6) c = 5;
    for (let i = 0; i < SIZE; i++) for (const x of [c, c - 1]) if (g[up ? SIZE - 1 - i : i][x] === null) out.push([up ? SIZE - 1 - i : i, x]);
    up = !up;
  }
  return out;
}

export function encode(text) {
  const g = frame();
  const bits = wordsOf(text).flatMap((w) => [7, 6, 5, 4, 3, 2, 1, 0].map((i) => (w >> i) & 1));
  path(g).forEach(([r, c], i) => (g[r][c] = (bits[i] || 0) ^ ((r + c) % 2 ? 0 : 1)));
  return g;
}

// What is drawn as single dots. The three eyes and the middle are drawn by the page
export function dots(g, middle = true) {
  const out = [];
  const inEye = (r, c) => (r < 7 && (c < 7 || c >= SIZE - 7)) || (r >= SIZE - 7 && c < 7);
  const inMiddle = (v) => v >= MIDDLE[0] && v <= MIDDLE[1];
  g.forEach((row, r) => row.forEach((on, c) => on && !inEye(r, c) && !(middle && inMiddle(r) && inMiddle(c)) && out.push([c, r])));
  return out;
}
