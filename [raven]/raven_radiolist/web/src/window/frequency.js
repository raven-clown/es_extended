// What stays of a typed frequency: digits and one point, no more behind it than the server takes
export function clean(raw, decimals = 2) {
  const [whole, ...rest] = String(raw ?? "").replace(/,/g, ".").replace(/[^\d.]/g, "").split(".");
  const front = whole.slice(0, 6).replace(/^0+(?=\d)/, "");
  if (!rest.length || decimals < 1) return front;
  return `${front || "0"}.${rest.join("").slice(0, decimals)}`;
}

/** @returns the number, or null while it is none within the range */
export function read(text, min, max) {
  if (!/^\d+(\.\d*)?$/.test(text)) return null;
  const value = Number(text);
  return value >= Number(min) && value <= Number(max) ? value : null;
}

// The scale glides with the number, a long way is cut so it never races
export const shiftBy = (before, now) => (before === null || now === null ? 0 : Math.max(-12, Math.min(12, now - before)));
