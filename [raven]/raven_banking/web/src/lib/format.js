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

export function shape(number, format) {
  const text = String(number ?? "").replace(/\D/g, "");
  let place = 0;
  let out = "";
  for (const sign of String(format ?? "")) {
    if (place >= text.length) return out;
    out += sign === "#" ? text[place++] : sign;
  }
  return out + text.slice(place);
}

export function hide(text, shown = 5) {
  let left = (String(text ?? "").match(/\d/g) ?? []).length - shown;
  return String(text ?? "").replace(/\d/g, (digit) => (left-- > 0 ? "x" : digit));
}

export const clock = (date) => `${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;

export function when(at, now, months = [], words = {}) {
  const then = new Date(at * 1000);
  const today = new Date(now * 1000);
  const time = clock(then);
  const day = (d) => Math.round(new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime() / 86400000);
  const gap = day(today) - day(then);
  if (gap <= 0) return { day: words.today ?? "", time, today: true };
  if (gap === 1) return { day: words.yesterday ?? "", time };
  return { day: `${then.getDate()} ${months[then.getMonth()] ?? then.getMonth() + 1}`, time };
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

export function rgb(hex) {
  const text = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(hex ?? "")?.[1];
  if (!text) return "10, 175, 251";
  const full = text.length === 3 ? [...text].map((c) => c + c).join("") : text;
  return [0, 2, 4].map((i) => parseInt(full.slice(i, i + 2), 16)).join(", ");
}
