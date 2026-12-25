const whole = new Intl.NumberFormat("en-US");

export function num(n) {
  return whole.format(Math.floor(Number(n) || 0));
}

export function short(n) {
  n = Math.floor(Number(n) || 0);
  const a = Math.abs(n);
  if (a < 1e6) return whole.format(n);
  const [d, s] = a < 1e9 ? [1e6, "M"] : [1e9, "B"];
  return `${n < 0 ? "-" : ""}${(Math.floor((a / d) * 100) / 100).toFixed(2).replace(/\.?0+$/, "")}${s}`;
}

export function money(n) {
  return "$" + short(n);
}

export function moneyFull(n) {
  return "$" + num(n);
}

export function countOf(e) {
  return e.t === "account" ? money : num;
}

export function fullOf(e, n) {
  return e.t === "account" ? moneyFull(n) : undefined;
}

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%[sd]/g, () => String(args[i++] ?? ""));
}

export function sc(s) {
  s = String(s ?? "");
  if (s.length <= 2 || /[a-z]/.test(s) || !/[A-Z]/.test(s)) return s;
  return s.charAt(0) + s.slice(1).toLowerCase();
}

export function span(seconds) {
  seconds = Math.max(0, Math.floor(seconds));
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  if (d > 0) return `${d}d ${h}h`;
  if (h > 0) return `${h}h ${m}m`;
  if (m > 0) return `${m}m`;
  return `${seconds % 60}s`;
}
