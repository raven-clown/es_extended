const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

const light = new Intl.NumberFormat("en-US", { maximumFractionDigits: 1 });

export const weight = (n) => light.format(Number(n) || 0);

// The size of a price in the foot of a card, so that the whole number can be read
export const priceSize = (letters) => Math.max(8, Math.min(14.5, Math.floor((74 / (letters * 0.6)) * 10) / 10));

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%([sd%])/g, (_, sign) => (sign === "%" ? "%" : String(args[i++] ?? "")));
}

export const digits = (text, most = 6) => String(text ?? "").replace(/\D/g, "").replace(/^0+/, "").slice(0, most);

// "24 December", with the year when it is another one
export function day(at, months = [], now = Date.now() / 1000) {
  const then = new Date(Number(at) * 1000);
  if (!(at > 0) || Number.isNaN(then.getTime())) return "";
  const year = then.getFullYear() === new Date(now * 1000).getFullYear() ? "" : ` ${then.getFullYear()}`;
  return `${then.getDate()} ${months[then.getMonth()] ?? then.getMonth() + 1}${year}`;
}

// 202611 as "November 2026"
export function month(value, months = []) {
  const name = months[(Number(value) % 100) - 1];
  return name ? `${name} ${Math.floor(value / 100)}` : "";
}

// The board of everybody without a gang has no name of its own
export const board = (name, citizens) => (name === "*" ? citizens : (name ?? ""));
