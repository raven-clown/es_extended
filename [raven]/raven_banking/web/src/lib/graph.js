export function daysOf(book, now) {
  const count = Number(book?.count) || 0;
  if (count < 1) return [];
  const flat = Array.isArray(book.days) ? book.days : [];
  const rows = Array.from({ length: count }, (_, i) => {
    return { at: ((Number(book.today) || 0) - (count - 1 - i) * 86400 + 43200) * 1000, into: 0, out: 0, balance: 0 };
  });
  for (let i = 0; i + 2 < flat.length; i += 3) {
    const row = rows[flat[i]];
    if (row) Object.assign(row, { into: flat[i + 1], out: flat[i + 2] });
  }
  let left = book.balance ?? now;
  for (let i = count - 1; i >= 0; i -= 1) {
    rows[i].balance = Math.max(0, left);
    left -= rows[i].into - rows[i].out;
  }
  rows[count - 1].balance = Math.max(0, now);
  return rows;
}

export function barsOf(days, least = 0.03) {
  const high = Math.max(0, ...days.flatMap((day) => [day.into, day.out]));
  const part = (n) => (n > 0 ? Math.max(least, n / high) : 0);
  return days.map((day) => ({ into: part(day.into), out: part(day.out) }));
}

export function scaleOf(values) {
  const high = Math.max(0, ...values);
  if (!high) return { to: 1, ticks: [0] };
  const rough = high / 3;
  const power = 10 ** Math.floor(Math.log10(Math.max(1, rough)));
  const step = Math.max(1, [1, 2, 2.5, 5, 10].map((n) => n * power).find((n) => n >= rough));
  const ticks = [];
  for (let at = 0; at < high + step; at += step) ticks.push(at);
  return { to: ticks[ticks.length - 1], ticks };
}

export function short(n) {
  for (const [size, sign] of [[1e12, "T"], [1e9, "B"], [1e6, "M"], [1e3, "K"]]) {
    if (n >= size) return `${Number((n / size).toFixed(n >= size * 100 ? 0 : 2))}${sign}`;
  }
  return String(Math.round(n));
}
