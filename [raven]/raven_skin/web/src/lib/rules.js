// A held button gets faster: the steps so far as the wait until the next one and how far it goes
export function pace(steps) {
  if (steps === 0) return { wait: 320, step: 1 };
  if (steps < 8) return { wait: 110, step: 1 };
  if (steps < 30) return { wait: 60, step: 1 };
  return { wait: 60, step: 5 };
}

export const WHOLE = -1;

export const differs = (wanted, owned) => Object.fromEntries(Object.entries(wanted).filter(([key, value]) => owned[key] !== value));

export const touched = (parts, changes) => parts.filter((part) => part.rows.some((row) => row.key in changes));

export function priceOf(parts, once) {
  if (parts.length === 0) return 0;
  return once ?? parts.reduce((sum, part) => sum + part.price, 0);
}

// Part, then number: every lock there is on it
export function lockIndex(locks) {
  const out = new Map();
  for (const lock of locks) {
    if (!out.has(lock.part)) out.set(lock.part, new Map());
    const pieces = out.get(lock.part);
    const entry = { ...lock, colours: lock.colours ? new Set(lock.colours) : null };
    for (const piece of lock.pieces) {
      if (!pieces.has(piece)) pieces.set(piece, []);
      pieces.get(piece).push(entry);
    }
  }
  return out;
}

// The list after the server told about one lock: { lock } is new or has another rule, { gone } is its number
export function withLock(locks, { lock, gone }) {
  if (gone != null) return locks.filter((one) => one.id !== gone);
  return locks.some((one) => one.id === lock.id) ? locks.map((one) => (one.id === lock.id ? lock : one)) : [...locks, lock];
}

// Pages of the staff menu and the one it starts with. Trying clothes on is always there
export function staffPages({ canLock, copy, target }) {
  return { pages: ["try", canLock && "locks", copy && "copy"].filter(Boolean), first: target != null && copy ? "copy" : "try" };
}

// Without a colour only a lock on every colour counts
export function lockOf(index, sex, part, piece, colour) {
  const list = index.get(part)?.get(piece) ?? [];
  return list.find((lock) => (lock.sex == null || lock.sex === sex) && (!lock.colours || (colour != null && lock.colours.has(colour)))) ?? null;
}

// For staff: the lock on every colour, or with a colour the one on just that colour
export const lockAt = (list, sex, part, piece, colour) =>
  list.find((lock) => (lock.sex == null || lock.sex === sex) && lock.part === part && lock.pieces.includes(piece) && (colour == null ? !lock.colours : (lock.colours?.includes(colour) ?? false))) ?? null;

export function spans(numbers) {
  const out = [];
  for (let i = 0; i < numbers.length; i += 1) {
    const from = i;
    while (numbers[i + 1] === numbers[i] + 1) i += 1;
    if (i - from > 1) out.push(`${numbers[from]}-${numbers[i]}`);
    else out.push(...numbers.slice(from, i + 1));
  }
  return out.join(", ");
}

// The rows of a part belong together: a style with how strong it is and its colours
export function strengthOf(part, row) {
  const at = part.rows.indexOf(row);
  const next = part.rows[at + 1];
  return row.how === "style" && next?.how === "opacity" ? next.key : null;
}

// Something on the skin that can not be seen is the same as nothing
export const styleShown = (style, strength) => (strength === 0 ? -1 : style);

export function pickStyle(value, key, strength, now, owned) {
  if (value < 0) {
    if (strength && styleShown(owned[key], owned[strength]) < 0) return { [key]: owned[key], [strength]: owned[strength] };
    return strength ? { [key]: -1, [strength]: 0 } : { [key]: -1 };
  }
  return strength && now[strength] === 0 ? { [key]: value, [strength]: owned[strength] || 10 } : { [key]: value };
}

// Another piece starts with its first colour, the one that is worn with its own
export function pickPiece(part, value, owned) {
  if (!part.colour) return { [part.piece]: value };
  return { [part.piece]: value, [part.colour]: owned[part.piece] === value ? owned[part.colour] : 0 };
}

export function pieces({ least, most, text = "", names, hidden }) {
  const out = [];
  const wanted = text.trim().toLowerCase();
  const number = /^\d+$/.test(wanted);
  for (let n = least; n <= most; n += 1) {
    if (hidden?.(n)) continue;
    if (wanted && !(number ? n >= 0 && String(n).startsWith(wanted) : (names?.(n) ?? "").toLowerCase().includes(wanted))) continue;
    out.push(n);
  }
  return out;
}

// The rows of a long list that can be seen, and two more on both sides
export function windowOf({ top, height, rowHeight, rows, spare = 2 }) {
  const first = Math.max(0, Math.floor(top / rowHeight) - spare);
  return { first, last: Math.min(rows, Math.ceil((top + height) / rowHeight) + spare) };
}

export function near(list, value, by) {
  if (list.length === 0) return value;
  const at = list.indexOf(value);
  if (at >= 0) return list[Math.min(list.length - 1, Math.max(0, at + by))];
  return by > 0 ? (list.find((n) => n > value) ?? list[list.length - 1]) : (list.findLast?.((n) => n < value) ?? [...list].reverse().find((n) => n < value) ?? list[0]);
}

export function luaText(parts, clothes) {
  const out = [];
  for (const part of parts) {
    for (const row of part.rows) if (row.key in clothes) out.push(`${row.key} = ${clothes[row.key]}`);
  }
  return `{ ${out.join(", ")} }`;
}

export const wears = (skin, clothes) => Object.entries(clothes).every(([key, value]) => skin[key] === value);

export function findLocks(list, { text = "", sex = null, label }) {
  const words = text.trim().toLowerCase().split(/\s+/).filter(Boolean);
  return list.filter((lock) => {
    if (sex !== null && lock.sex != null && lock.sex !== sex) return false;
    const line = `${label(lock.part)} ${lock.pieces.join(" ")} ${lock.why} ${lock.by ?? ""}`.toLowerCase();
    return words.every((word) => line.includes(word));
  });
}
