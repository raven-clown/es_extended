const ORDER = ["favorites", "nearby", "own", "recent"];

export function listOf(groups) {
  const seen = new Set();
  const out = [];
  for (const key of ORDER) {
    const rows = (groups[key] ?? []).filter((row) => !seen.has(row.number) && seen.add(row.number));
    if (rows.length) out.push({ key, title: key }, ...rows.map((row) => ({ key: `n${row.number}`, row, group: key })));
  }
  return out;
}

export function called(row, pins) {
  const pin = pins?.find((entry) => entry.number === row?.number);
  const nick = pin?.nick || "";
  const name = pin?.name || row?.name || "";
  return { pinned: Boolean(pin), title: nick || name || row?.text || "", under: [nick && name, (nick || name) && row?.text].filter(Boolean).join(", ") };
}

export function pinnedAfter(pins, row, nick) {
  if (nick === false) return pins.filter((entry) => entry.number !== row.number);
  const next = { number: row.number, text: row.text, name: row.name ?? "", nick: nick || undefined };
  return pins.some((entry) => entry.number === row.number) ? pins.map((entry) => (entry.number === row.number ? { ...entry, nick: next.nick } : entry)) : [...pins, next];
}
