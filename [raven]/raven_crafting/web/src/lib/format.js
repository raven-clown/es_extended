const whole = new Intl.NumberFormat("en-US");

export function num(n) {
  return whole.format(Math.floor(Number(n) || 0));
}

export function short(n) {
  n = Math.floor(Number(n) || 0);
  const a = Math.abs(n);
  if (a < 1e5) return whole.format(n);
  const [d, s] = a < 1e6 ? [1e3, "K"] : a < 1e9 ? [1e6, "M"] : [1e9, "B"];
  return `${n < 0 ? "-" : ""}${(Math.floor((a / d) * 10) / 10).toFixed(1).replace(/\.0$/, "")}${s}`;
}

export function amount(thing, n) {
  return thing.kind === "account" ? "$" + short(n) : short(n);
}

export function percent(n) {
  return String(Math.round((Number(n) || 0) * 100) / 100);
}

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%[sd]/g, () => String(args[i++] ?? ""));
}

export function span(seconds) {
  seconds = Math.max(0, Math.ceil(seconds));
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  if (d > 0) return `${d}d ${h}h`;
  if (h > 0) return `${h}h ${m}m`;
  if (m > 0) return `${m}m ${seconds % 60}s`;
  return `${seconds}s`;
}

export function duration(ms) {
  const seconds = Math.max(0, Number(ms) || 0) / 1000;
  return seconds < 60 ? `${Math.round(seconds * 10) / 10}s` : span(seconds);
}
