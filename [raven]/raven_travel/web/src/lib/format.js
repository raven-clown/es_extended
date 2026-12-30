const whole = new Intl.NumberFormat("en-US");

export const num = (n) => whole.format(Math.trunc(Number(n) || 0));

export function fill(text, ...args) {
  let i = 0;
  return String(text ?? "").replace(/%([sd%])/g, (_, sign) => (sign === "%" ? "%" : String(args[i++] ?? "")));
}
