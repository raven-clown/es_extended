// Which rows are on screen. Plain numbers, the first row is 0

// The first row to show so that the chosen one is among them, without moving more than needed
export function follow(top, at, shown, count) {
  if (at < top) top = at;
  if (at >= top + shown) top = at - shown + 1;
  return Math.max(0, Math.min(top, count - shown));
}

// Rows that have to exist: what shows now and what is still gliding away
export function span(tops, shown, count, extra = 1) {
  return [Math.max(0, Math.min(...tops) - extra), Math.min(count, Math.max(...tops) + shown + extra)];
}

// The first rows of a moment ago whose rows may still be seen, the last one is where the list goes now
export function recent(tops, next, now, ms) {
  const last = tops[tops.length - 1];
  const all = last && last.top !== next ? [...tops.slice(0, -1), { top: last.top, left: now }, { top: next }] : tops;
  return all.filter((one) => one.left === undefined || now - one.left < ms);
}

// How many rows fit between the margins
export const fits = (wanted, height, rest, row) => Math.max(1, Math.min(wanted, Math.floor((height - rest) / row)));

// Shares of the width for the columns of a table, from the width their content would like
export const shares = (wishes, least = 90, most = 460) => wishes.map((wish) => Math.round(Math.max(least, Math.min(most, wish))));

export const cross = (a, b) => a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom;
