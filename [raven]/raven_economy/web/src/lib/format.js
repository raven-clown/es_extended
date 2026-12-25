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

// A Thai word can start with a vowel, which says nothing alone
export function initial(label) {
  const text = String(label || "").trim();
  return (Array.from(text.replace(/^[\u0e40-\u0e44]+/, "") || text)[0] ?? "?").toUpperCase();
}

// The build shortens 250ms to .25s
export function msOf(time) {
  const n = parseFloat(time);
  return /\d\s*s\s*$/.test(time) ? n * 1000 : n;
}

export function span(seconds, t) {
  const unit = (key, n) => fill(t("time_" + key), n);
  seconds = Math.max(0, Math.floor(seconds));
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  if (d > 0) return `${unit("d", d)} ${unit("h", h)}`;
  if (h > 0) return `${unit("h", h)} ${unit("m", m)}`;
  if (m > 0) return unit("m", m);
  return unit("s", seconds % 60);
}
