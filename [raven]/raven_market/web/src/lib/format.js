const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

const light = new Intl.NumberFormat("en-US", { maximumFractionDigits: 1 });

export const weight = (n) => light.format(Number(n) || 0);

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

// "2026-11" as "November 2026". Anything else stays as it is
export function month(text, months = []) {
  const parts = /^(\d{4})-(\d{1,2})$/.exec(String(text ?? ""));
  return parts && months[parts[2] - 1] ? `${months[parts[2] - 1]} ${parts[1]}` : String(text ?? "");
}
