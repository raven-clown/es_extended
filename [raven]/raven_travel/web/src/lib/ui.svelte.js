import { SvelteMap } from "svelte/reactivity";
import { fetchNui, inGame } from "./nui.js";
import { fill, num } from "./format.js";
import { left } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  locale: {},
  currency: "$",
  side: "center",
  images: {},
  zones: [],
  since: 0,
  now: 0,
  asked: 0,
  word: null,
});
export const states = new SvelteMap();
export const mock = { answer: null };

export const t = (key) => ui.locale[key] ?? key;
export const say = (key, ...args) => fill(t(key), ...args);
export const money = (n) => `${ui.currency}${num(n)}`;

const list = (value) => (Array.isArray(value) ? value : []);

export function setStates(raw) {
  const rows = list(raw);
  const seen = new Set(rows.map((row) => row.index));
  for (const index of [...states.keys()]) if (!seen.has(index)) states.delete(index);
  for (const row of rows) states.set(row.index, row);
  ui.since = ui.now = performance.now();
}

export function setLook(look = {}) {
  ui.side = look.side ?? "center";
  document.documentElement.style.setProperty("--ui-scale", String(Math.min(1.5, Math.max(0.6, Number(look.scale) || 1))));
}

export function load(msg) {
  Object.assign(ui, { locale: msg.locale ?? {}, currency: msg.currency ?? "$", images: msg.images ?? {}, zones: list(msg.zones), asked: 0, word: null });
  setLook(msg.look);
  setStates(msg.states);
}

export const leftOf = (index) => left(states.get(index), ui.since, ui.now);

export async function ask(name, body = {}) {
  const answer = inGame ? await fetchNui(name, body) : await (mock.answer?.(name, body) ?? { ok: false });
  return answer ?? { ok: false };
}

let looking = false;

export async function look() {
  if (looking || ui.asked) return;
  looking = true;
  const answer = await ask("look");
  looking = false;
  if (answer.ok && ui.shown) setStates(answer.states);
}

let wordTimer = 0;

export async function go(index) {
  if (ui.asked || states.get(index)?.why) return;
  ui.asked = index;
  const answer = await ask("go", { index });
  ui.asked = 0;
  if (answer.ok || !answer.text || ui.closing) return;
  clearTimeout(wordTimer);
  ui.word = { text: answer.text };
  wordTimer = setTimeout(() => (ui.word = null), 4500);
  look();
}
