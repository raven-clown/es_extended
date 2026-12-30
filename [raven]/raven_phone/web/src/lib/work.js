// Work notifications without the page: a number for each row says what is off, the same as shared/domain/work.lua
export const OFF = 1;
export const SILENT = 2;
export const STILL = 4;
export const HIDDEN = 8;
export const ALL = 15;

export const PARTS = { sound: SILENT, vibration: STILL, banner: HIDDEN };
// What the page calls a list may come as an object when it is empty
export const listOf = (v) => (Array.isArray(v) ? v : []);

export const isLocked = (rule, key) => listOf(rule.locked).includes(key);

// What was chosen, without the break
export const chosen = (rows, rule, key) => (isLocked(rule, key) ? 0 : rows?.[key] ?? (listOf(rule.off).includes(key) ? OFF : 0));

// The text next to a row: the key of the locale
export function saysOf(bits, parts = Object.keys(PARTS)) {
  if (bits & OFF) return "off";
  const left = parts.filter((name) => !(bits & PARTS[name]));
  if (left.length === parts.length) return "on";
  if (!left.length) return "work_only_list";
  return left.length === 1 ? `work_only_${left[0]}` : "work_some";
}
