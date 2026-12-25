const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

export function clock(seconds) {
  const all = Math.max(0, Math.trunc(Number(seconds) || 0));
  const two = (n) => String(n).padStart(2, "0");
  const hours = Math.floor(all / 3600);
  const minutes = Math.floor((all % 3600) / 60);
  return hours ? `${hours}:${two(minutes)}:${two(all % 60)}` : `${minutes}:${two(all % 60)}`;
}

export const fill = (text, values = {}) => String(text ?? "").replace(/\{(\w+)\}/g, (all, key) => (key in values ? String(values[key]) : all));

// The number apart from its unit, so it can be written bigger: ["", "640", " m"]
export function parts(text, value) {
  const [before, ...after] = String(text ?? "").split("{n}");
  return [before, String(value), after.join("")];
}

export function distance(meters, locale) {
  const m = Math.max(0, Number(meters) || 0);
  return m < 1000 ? parts(locale.meters, Math.round(m)) : parts(locale.kilometers, (m / 1000).toFixed(m < 10000 ? 1 : 0));
}
