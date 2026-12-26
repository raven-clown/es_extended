// The chat of a match and the reports of the council. Everything here only changes the object it gets, `now` is in ms

const KEPT = 30;

export const quiet = () => ({ tab: "side", side: [], council: [], open: false, shown: false, by: null, reached: null, stuck: false, heads: [0, 0], wish: null });

export const nobody = () => ({ names: [], shown: true, picked: 0, follow: 0, reports: [], hands: {}, talk: null });

const keep = (list, line) => [...list, line].slice(-KEPT);

// row = { to, place, text, name }, a name is only there for the council
export function said(chat, match, row, to, id) {
  const council = row.to === to.council;
  const person = match.people[row.place];
  const line = { id, me: row.place === match.place, council: Boolean(row.name), name: row.name ?? person?.name ?? "", text: row.text };
  chat[council ? "council" : "side"] = keep(council ? chat.council : chat.side, line);
  if (council && line.me) chat.reached = chat.by ? chat.reached : null;
  if (!chat.open) chat.tab = council ? "council" : "side";
}

// Something the page says by itself. Without reports there is only the tab of the own side
export function note(chat, text, id, reports = true) {
  const tab = reports ? "council" : "side";
  chat[tab] = keep(chat[tab], { id, note: true, text });
  if (!chat.open) chat.tab = tab;
}

export const isHead = (chat, match) => match.place > 0 && chat.heads.includes(match.place);

// A new state of a report, or only its number when it is done
export function report(list, row, now) {
  const rest = list.filter((one) => one.id !== row.id);
  if (!row.code) return rest;
  return [...rest, { ...row, since: now - (row.age ?? 0) }].sort((a, b) => Boolean(a.by) - Boolean(b.by) || a.since - b.since);
}

export const counts = (list) => [list.filter((one) => !one.by).length, list.filter((one) => one.by).length];

// The numbers of the client: place, x, y and size of each name in parts of a thousand
export function names(flat) {
  const out = [];
  for (let i = 0; i + 3 < flat.length; i += 4) out.push({ place: flat[i], x: flat[i + 1] / 10, y: flat[i + 2] / 10, size: flat[i + 3] / 1000 });
  return out;
}
