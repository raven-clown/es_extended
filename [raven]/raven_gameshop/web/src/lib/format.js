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

export function percent(n) {
  n = Number(n) || 0;
  if (n > 0 && n < 0.01) return "<0.01%";
  return `${Number(n.toFixed(n >= 10 ? 1 : 2))}%`;
}

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%[sd]/g, () => String(args[i++] ?? ""));
}

export function span(seconds, words = {}) {
  seconds = Math.max(0, Math.ceil(seconds));
  const unit = (n, name) => `${n}${words[name] ?? name}`;
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  if (d > 0) return `${unit(d, "d")} ${unit(h, "h")}`;
  if (h > 0) return `${unit(h, "h")} ${unit(m, "m")}`;
  if (m > 0) return `${unit(m, "m")} ${unit(seconds % 60, "s")}`;
  return unit(seconds, "s");
}
