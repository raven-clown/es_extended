const whole = new Intl.NumberFormat("en-US");

export function num(n) {
  return whole.format(Math.trunc(Number(n) || 0));
}

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%[sd]/g, () => String(args[i++] ?? ""));
}

export function digits(text, most = 12) {
  return String(text ?? "").replace(/\D/g, "").replace(/^0+/, "").slice(0, most);
}

export const clock = (date) => `${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;

export function when(at, now, months = [], words = {}) {
  const then = new Date(at * 1000);
  const today = new Date(now * 1000);
  const day = (d) => Math.round(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86400000);
  const gap = day(today) - day(then);
  if (gap <= 0) return `${words.today ?? ""} ${clock(then)}`.trim();
  if (gap === 1) return `${words.yesterday ?? ""} ${clock(then)}`.trim();
  return `${then.getDate()} ${months[then.getMonth()] ?? then.getMonth() + 1}${then.getFullYear() === today.getFullYear() ? "" : ` ${then.getFullYear()}`}`;
}

export function countdown(seconds, long = "%s d %s h") {
  const left = Math.max(0, Math.ceil(seconds));
  const two = (n) => String(n).padStart(2, "0");
  if (left >= 86400) return fill(long, Math.floor(left / 86400), Math.floor((left % 86400) / 3600));
  if (left >= 3600) return `${Math.floor(left / 3600)}:${two(Math.floor((left % 3600) / 60))}:${two(left % 60)}`;
  return `${Math.floor(left / 60)}:${two(left % 60)}`;
}

export function initial(name) {
  const letters = [...String(name ?? "").trim()];
  const first = /[เ-ไ]/.test(letters[0] ?? "") ? letters[1] : letters[0];
  return (first ?? "").toUpperCase();
}

export function toneOf(name) {
  let sum = 7;
  for (const sign of String(name ?? "")) sum = (sum * 131 + sign.codePointAt(0)) % 1000003;
  return sum % 6;
}
