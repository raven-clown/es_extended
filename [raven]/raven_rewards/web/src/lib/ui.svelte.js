import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { clock, pageOf } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  locale: {},
  months: [],
  currency: "$",
  side: "center",
  images: "",
  cars: {},
  face: "",
  has: { today: true, calendar: true, streak: true, idle: false },
  rewards: { today: [], normal: [], premium: [], steps: [], length: 0 },
  page: pageOf(null, 0),
  time: { seconds: 0, played: 0, left: 0 },
  asked: "",
  word: null,
});

export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const say = (key, ...args) => fill(t(key), ...args);
export const money = (n) => `${ui.currency}${num(n)}`;

const list = (value) => (Array.isArray(value) ? value : []);
const now = () => performance.now();

export function setPage(raw) {
  if (!raw) return;
  ui.page = pageOf(raw, now());
  tick();
}

export function tick() {
  const time = clock(ui.page, now());
  if (time.seconds !== ui.time.seconds || time.left !== ui.time.left || time.played !== ui.time.played) ui.time = time;
}

export function load(msg) {
  const look = msg.look ?? {};
  const rewards = msg.rewards ?? {};
  Object.assign(ui, {
    locale: msg.locale ?? {},
    months: list(msg.months),
    currency: msg.currency ?? "$",
    side: look.side ?? "center",
    images: String(msg.images ?? ""),
    cars: msg.cars ?? {},
    face: "",
    has: { ...msg.has },
    rewards: { today: list(rewards.today), normal: list(rewards.normal), premium: list(rewards.premium), steps: list(rewards.steps), length: Number(rewards.length) || 0 },
    asked: "",
    word: null,
  });
  setPage(msg.page);
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, Number(look.scale) || 1))));
}

export async function ask(name, body = {}) {
  const answer = inGame ? await fetchNui(name, body) : await (mock.answer?.(name, body) ?? { ok: false });
  if (ui.shown && !ui.closing) setPage(answer?.page);
  return answer ?? { ok: false };
}

export function amountOf(thing) {
  if (thing.kind === "account") return money(thing.count);
  if (thing.kind === "vehicle") return thing.days ? (thing.days === 1 ? t("days_one") : say("days", num(thing.days))) : "";
  return thing.count > 1 || thing.kind === "custom" ? `x${num(thing.count)}` : "";
}

export function nameOf(entry) {
  if (entry.label) return entry.label;
  const thing = entry.things[0];
  const first = thing.kind === "account" ? money(thing.count) : [thing.label ?? thing.name, thing.count > 1 ? `x${num(thing.count)}` : ""].filter(Boolean).join(" ");
  return entry.things.length > 1 ? say("got_more", first, num(entry.things.length - 1)) : first;
}

let wordTimer = 0;

function tell(kind, text) {
  clearTimeout(wordTimer);
  ui.word = { kind, text };
  wordTimer = setTimeout(() => (ui.word = null), 4500);
}

const keyOf = (kind, entry, premium) => `${kind}:${entry.slot}:${premium ? 1 : 0}`;
export const isAsked = (kind, entry, premium) => ui.asked === keyOf(kind, entry, premium);

async function claim(kind, entry, premium) {
  ui.asked = keyOf(kind, entry, premium);
  const slot = kind === "streak" ? ui.page.base + entry.slot : entry.slot;
  const answer = await ask("claim", { kind, slot, premium });
  ui.asked = "";
  return answer;
}

export async function take(kind, entry, premium = false) {
  if (ui.asked) return;
  const answer = await claim(kind, entry, premium);
  if (answer.ok) tell("good", say("got", nameOf(entry)));
  else if (answer.text) tell(answer.waits ? "waits" : "bad", answer.text);
}

// One after the other. What was refused is said once, the others are still taken
export async function takeAll(rows) {
  if (ui.asked || !rows.length) return;
  let last = null;
  let bad = null;
  let count = 0;
  for (const row of rows) {
    if (!ui.shown || ui.closing) return;
    const answer = await claim(row.kind, row.entry, row.premium);
    if (answer.ok) {
      last = row.entry;
      count += 1;
    } else bad = answer.text ? answer : bad;
  }
  if (bad) tell(bad.waits ? "waits" : "bad", bad.text);
  else if (last) tell("good", say("got", count > 1 ? say("got_more", nameOf(last), num(count - 1)) : nameOf(last)));
}

export function picturesOf(thing) {
  if (thing.image && /[:/]/.test(thing.image)) return [thing.image];
  const car = thing.kind === "vehicle";
  const folder = car ? String(ui.cars?.path ?? "") : ui.images;
  const name = String(thing.image ?? thing.name ?? "");
  if (!folder || !name) return [];
  const slash = folder.endsWith("/") ? "" : "/";
  const ext = car ? (ui.cars?.ext ?? ".png") : ".png";
  return [...new Set([name, name.toLowerCase()])].map((file) => `${folder}${slash}${encodeURIComponent(file)}${ext}`);
}
