const DAY = 86400;
const WEEK = 7 * DAY;
const two = (n) => String(n).padStart(2, "0");

export function hms(seconds) {
  const all = Math.max(0, Math.floor(seconds));
  return `${two(Math.floor(all / 3600))}:${two(Math.floor(all / 60) % 60)}:${two(all % 60)}`;
}

// Short, for a time that is waited for: 1:10:08 or 9:59
export function rest(seconds) {
  const all = Math.max(0, Math.floor(seconds));
  const hours = Math.floor(all / 3600);
  const minutes = Math.floor(all / 60) % 60;
  return hours ? `${hours}:${two(minutes)}:${two(all % 60)}` : `${minutes}:${two(all % 60)}`;
}

// Minutes of the day as 18:00
export const timeOf = (minutes) => `${two(Math.floor(minutes / 60) % 24)}:${two(minutes % 60)}`;

// Seconds of the week, 0 is Monday at midnight
export const clockOf = (page, passed) => ((page?.clock ?? 0) + passed) % WEEK;

// The round that runs or comes next, and the times of its day
export function roundsOf(event, clock) {
  const today = Math.floor(clock / DAY);
  const gone = clock % DAY;
  const on = (day) => !event.days || event.days.includes((((today + day) % 7) + 7) % 7);
  let running = null;
  let next = null;
  for (let day = -1; day <= 7; day += 1) {
    if (!on(day)) continue;
    for (const at of event.times) {
      const left = day * DAY + at * 60 - gone;
      if (left <= 0 && left > -event.lasts * 60) running = { at, day, left };
      else if (left > 0 && (!next || left < next.left)) next = { at, day, left };
    }
  }
  const now = running ?? next;
  if (!now) return null;
  return {
    left: now.left,
    day: now.day,
    weekday: (((today + now.day) % 7) + 7) % 7,
    running: running !== null,
    open: running !== null || now.left <= event.before * 60,
    times: event.times.map((at) => ({ text: timeOf(at), lit: at === now.at, past: at !== now.at && now.day * DAY + at * 60 - gone <= 0 })),
  };
}

// The day of the month on the server in so many days. The clock of the player is close enough to know the week
export function dateOf(clock, days, now = Date.now()) {
  const own = new Date(now);
  const here = ((own.getDay() + 6) % 7) * DAY + own.getHours() * 3600 + own.getMinutes() * 60 + own.getSeconds();
  const apart = ((((clock - here + WEEK / 2) % WEEK) + WEEK) % WEEK) - WEEK / 2;
  const there = new Date(now + apart * 1000);
  there.setDate(there.getDate() + days);
  return there.getDate();
}

// How the wait for a round is said. Shortly after midnight is not tomorrow for somebody who waits at 23:50
export function waitOf(card) {
  if (card.running) return "running";
  if (card.day === 0 || card.left < 6 * 3600) return "starts";
  return card.day === 1 ? "tomorrow" : card.day < 7 ? "weekday" : "date";
}

// The cards of the schedule. A match that is planned has its own time, all of one mode are one card
export function cardsOf(events, battles, modes, clock, passed, days = [], now = Date.now()) {
  const out = [];
  for (const event of events ?? []) {
    const round = roundsOf(event, clock);
    if (round) out.push({ key: event.id, id: event.id, label: event.label, text: event.text, icon: event.icon, does: event.does, ...round });
  }
  const seen = new Map();
  for (const battle of battles ?? []) {
    const left = battle.left - passed;
    if (left <= 0) continue;
    const at = (clock % DAY) + left;
    const day = Math.floor(at / DAY);
    const weekday = (Math.floor(clock / DAY) + day) % 7;
    const date = day > 6 ? dateOf(clock, day, now) : undefined;
    const time = { text: `${day ? `${days[weekday] ?? ""} ` : ""}${date ? `${date}, ` : ""}${timeOf(Math.floor((at % DAY) / 60))}`, lit: false, past: false };
    const card = seen.get(battle.mode);
    if (card) {
      card.times.push(time);
      continue;
    }
    const mode = modes?.[battle.mode];
    if (!mode) continue;
    const fresh = { key: `battle:${battle.mode}`, id: `match:${battle.mode}`, label: mode.label, text: battle.note ?? mode.text, icon: mode.icon, does: mode.does, left, day, weekday, date, running: false, open: true, times: [{ ...time, lit: true }] };
    seen.set(battle.mode, fresh);
    out.push(fresh);
  }
  return out;
}

const soon = (card) => (card.running ? -1 : card.left);

// What comes first stands first. The order stays while the window is open, only the light goes on
export function ordered(cards, order) {
  const place = new Map(order.map((key, i) => [key, i]));
  return [...cards].sort((a, b) => (place.get(a.key) ?? 1e6) - (place.get(b.key) ?? 1e6) || soon(a) - soon(b));
}
export const orderOf = (cards) => [...cards].sort((a, b) => soon(a) - soon(b)).map((card) => card.key);
export const litOf = (cards) => cards.reduce((best, card) => (!best || soon(card) < soon(best) ? card : best), null)?.key ?? "";

// The rewards of today while the time goes on
export function discsOf(rewards, passed) {
  if (!rewards) return [];
  const seconds = rewards.seconds + (rewards.still ? 0 : passed);
  let before = 0;
  return (rewards.list ?? []).map((entry) => {
    const from = before;
    const until = entry.minutes * 60;
    before = until;
    return {
      ...entry,
      state: entry.state === "open" && seconds >= until ? "ready" : entry.state,
      part: entry.state === "locked" ? 0 : entry.state === "open" ? Math.min(1, Math.max(0, (seconds - from) / Math.max(1, until - from))) : 1,
    };
  });
}

// A choice shows at once. When it is refused, the last one that was taken comes back, also after several fast clicks
export function chooser(ask) {
  const taken = new WeakMap();
  return async function pick(line, value) {
    if (!taken.has(line)) taken.set(line, line.value);
    line.value = value;
    const answer = await ask("set", { name: line.id, value });
    if (answer.ok) taken.set(line, value);
    else if (line.value === value) {
      line.value = taken.get(line);
      return true;
    }
    return false;
  };
}

// The pages in the order they slide past
export function pagesOf(parts, has) {
  const rail = (parts.rail ?? []).map((entry) => entry.page).filter(Boolean);
  const cats = (parts.categories ?? []).filter((page) => page.buttons.length > 0).map((page) => page.name);
  return [...(has.overview ? ["home"] : []), ...cats, ...["news", "report", "settings"].filter((name) => rail.includes(name))];
}

export function pictureOf(image, images) {
  if (!image) return "";
  if (/[:/]/.test(image)) return image;
  const path = String(images?.path ?? "");
  if (!path) return "";
  return `${path}${path.endsWith("/") ? "" : "/"}${encodeURIComponent(image)}${images?.ext ?? ".webp"}`;
}

// Letters as the server counts them, the spaces around the text do not count
export const letters = (text) => [...String(text).replace(/\s+/g, " ").trim()].length;
