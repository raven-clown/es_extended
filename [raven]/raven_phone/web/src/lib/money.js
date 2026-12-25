// Everything about money that needs no phone: how it is written, what was typed, and the engraving of an account
export const amountText = (n) => String(Math.abs(Math.trunc(Number(n) || 0))).replace(/\B(?=(\d{3})+(?!\d))/g, ",");

export function shape(number, format) {
  const text = String(number ?? "");
  if ((format || "").replace(/[^#]/g, "").length !== text.length) return text;
  let at = 0;
  return format.replace(/#/g, () => text[at++]);
}

export const MOST_DIGITS = 10;
export function typeAmount(text, key) {
  if (key === "back") return text.slice(0, -1);
  const next = (text + key).replace(/^0+/, "");
  return next.length > MOST_DIGITS ? text : next;
}

// What each pays of a total. Rounded up, so who paid for all is not left with less
export const shareOf = (total, count) => (count > 0 ? Math.ceil(total / count) : 0);

// What digits can be: a phone number, the number of an account, or both
export function targetsOf(digits, pattern, format, phones) {
  const out = [];
  const places = pattern.replace(/[^#\d]/g, "");
  const fits = digits.length !== places.length || [...places].every((c, i) => c === "#" || c === digits[i]);
  const long = (format || "").replace(/[^#]/g, "").length;
  if (phones && digits.length >= 3 && fits && digits.length <= places.length) out.push("phone");
  if (long && digits.length === long && digits[0] !== "0") out.push("account");
  return out;
}

// Rows of a new first page in front of the ones that were loaded before
export function mergeRows(fresh, old) {
  if (!fresh.length) return [];
  const last = fresh[fresh.length - 1].id;
  const joined = old.some((r) => r.id >= last);
  return joined ? [...fresh, ...old.filter((r) => r.id < last)] : fresh;
}

export function byDay(rows) {
  const out = [];
  for (const row of rows) {
    const day = new Date(row.at * 1000).setHours(0, 0, 0, 0);
    if (!out.length || out[out.length - 1].day !== day) out.push({ day, rows: [] });
    out[out.length - 1].rows.push(row);
  }
  return out;
}

const point = (x, y) => `${x.toFixed(1)} ${y.toFixed(1)}`;

function seeds(number) {
  let n = 7;
  for (const c of String(number)) n = (n * 131 + c.charCodeAt(0)) % 1000003;
  return (from, to) => {
    n = (n * 48271 + 11) % 2147483647;
    return from + (n % (to - from + 1));
  };
}

// Fine lines like on a banknote. Every account has its own, made from its number
export function band(number, width, height) {
  const pick = seeds(number);
  const waves = pick(2, 4);
  const lines = 13;
  const lean = (pick(-10, 10) / 100) * height;
  const phase = pick(0, 628) / 100;
  const out = [];
  for (let i = 0; i < lines; i++) {
    const turn = (i / lines) * Math.PI * 2;
    let d = "";
    for (let x = 0; x <= width; x += 6) {
      const k = x / width;
      const mid = height * 0.55 + lean * (k - 0.5) * 2 + Math.sin(k * Math.PI * 2 + phase) * height * 0.1;
      const far = height * (0.2 + 0.13 * Math.sin(k * Math.PI * waves + phase));
      d += `${x ? "L" : "M"}${point(x, mid + far * Math.sin(k * Math.PI * waves * 2 + turn))}`;
    }
    out.push(d);
  }
  return out.join("");
}

export function rosette(number, radius) {
  const pick = seeds(`${number}r`);
  const leaves = pick(5, 9);
  const deep = pick(16, 30) / 100;
  const out = [];
  for (let i = 0; i < 9; i++) {
    const turn = (i / 9) * Math.PI * 2;
    let d = "";
    for (let a = 0; a <= 120; a++) {
      const angle = (a / 120) * Math.PI * 2;
      const r = radius * (1 - deep + deep * Math.sin(angle * leaves + turn));
      d += `${a ? "L" : "M"}${point(radius + r * Math.cos(angle), radius + r * Math.sin(angle))}`;
    }
    out.push(`${d}Z`);
  }
  return out.join("");
}
