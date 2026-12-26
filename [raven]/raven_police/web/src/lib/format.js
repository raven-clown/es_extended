export function clock(seconds) {
  const all = Math.max(0, Math.trunc(Number(seconds) || 0));
  const two = (n) => String(n).padStart(2, "0");
  const hours = Math.floor(all / 3600);
  const minutes = Math.floor((all % 3600) / 60);
  return hours ? `${hours}:${two(minutes)}:${two(all % 60)}` : `${minutes}:${two(all % 60)}`;
}

export const fill = (text, values = {}) => String(text ?? "").replace(/\{(\w+)\}/g, (all, key) => (key in values ? String(values[key]) : all));

export function distance(meters, L) {
  if (meters === null || meters === undefined) return "";
  const m = Math.max(0, Number(meters) || 0);
  return m < 1000 ? fill(L.meters, { n: Math.round(m) }) : fill(L.kilometers, { n: (m / 1000).toFixed(m < 10000 ? 1 : 0) });
}

const month = (L, index) => String(L.months).split(" ")[index] ?? String(index + 1);

// Without a day for today
export function when(at, now, L) {
  const then = new Date(at * 1000);
  const today = new Date(now * 1000);
  const time = `${String(then.getHours()).padStart(2, "0")}:${String(then.getMinutes()).padStart(2, "0")}`;
  return then.toDateString() === today.toDateString() ? time : `${then.getDate()} ${month(L, then.getMonth())} ${time}`;
}

// The day comes first, or the year. Whatever else is saved there stands as it is
export function birth(text, L) {
  const value = String(text ?? "");
  const [, d, m, y] = /^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$/.exec(value) ?? [];
  const [, year, mm, dd] = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(value) ?? [];
  const [day, at, of] = [Number(d ?? dd), Number(m ?? mm), y ?? year];
  return of && at >= 1 && at <= 12 ? `${day} ${month(L, at - 1)} ${of}` : value;
}

export function letters(name) {
  const words = String(name ?? "").trim().split(/\s+/).filter(Boolean);
  // A vowel in front of a Thai word is not its letter
  const first = (word) => [...word].find((sign) => !/[\u0E40-\u0E44]|\p{M}/u.test(sign)) ?? "";
  return (words.length > 1 ? [words[0], words.at(-1)] : words).map(first).join("").toUpperCase();
}

// A color of a gang bright enough to read on the card, null when it is none
export function legible(color) {
  const [, hex] = /^#?([0-9a-f]{6}|[0-9a-f]{3})$/i.exec(String(color ?? "").trim()) ?? [];
  if (!hex) return null;
  const full = hex.length === 3 ? [...hex].map((sign) => sign + sign).join("") : hex;
  let rgb = [0, 2, 4].map((i) => parseInt(full.slice(i, i + 2), 16));
  const light = () => (0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]) / 255;
  while (light() < 0.45) rgb = rgb.map((value) => Math.ceil(value + (255 - value) * 0.15));
  return `rgb(${rgb.join(", ")})`;
}
