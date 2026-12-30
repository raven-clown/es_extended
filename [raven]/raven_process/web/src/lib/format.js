export function fill(text, ...values) {
  let i = 0;
  return String(text ?? "").replace(/%[sd]/g, () => String(values[i++] ?? ""));
}

// Five letters at most, so a number never leaves its card
export function short(value) {
  const n = Math.max(0, Math.floor(Number(value) || 0));
  if (n < 10000) return String(n);
  const [size, letter] = n < 1e6 ? [1e3, "k"] : n < 1e9 ? [1e6, "m"] : [1e9, "b"];
  const part = n / size;
  return `${part < 100 ? Math.floor(part * 10) / 10 : Math.floor(part)}${letter}`;
}

// 0:57, 12:05, 1:02:09
export function clock(ms) {
  const all = Math.max(0, Math.ceil(ms / 1000));
  const two = (n) => String(n).padStart(2, "0");
  const [h, m, s] = [Math.floor(all / 3600), Math.floor(all / 60) % 60, all % 60];
  return h ? `${h}:${two(m)}:${two(s)}` : `${m}:${two(s)}`;
}

export function span(ms, texts) {
  const s = Math.max(0, Math.round(ms / 1000));
  if (s < 60) return fill(texts.seconds, ms < 10000 ? Math.round(ms / 100) / 10 : s);
  const m = Math.floor(s / 60);
  return m < 60 ? fill(texts.minutes, m) : fill(texts.hours, Math.floor(m / 60), m % 60);
}

export const list = (things) => things.map((thing) => `${short(thing.count)} ${thing.label}`).join(", ");
