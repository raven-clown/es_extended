import { inGame } from "./nui.js";
import { mockLocale } from "./mock.js";
import { pairs, rarityOf, rankOf } from "./rules.js";
import { fill } from "./format.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  set: null,
  state: { left: [], chances: [], owned: [], limits: [] },
  held: {},
  title: "",
  tabs: [],
  tab: 0,
  options: { speed: 1, each: false, showOnly: false },
  idle: null,
  time: null,
  since: 0,
  clock: 0,
  phase: "rest",
  results: [],
  picks: [],
  holding: false,
  message: null,
  locale: inGame ? {} : { ...mockLocale },
  rarities: [],
  big: "legendary",
  images: "",
  vehicles: "",
  icons: {},
  customs: {},
});

let messageTimer = 0;
let serial = 0;

export function t(key) {
  return ui.locale[key] ?? key;
}

export function passed() {
  return Math.max(0, ui.clock - ui.since);
}

export function tick() {
  ui.clock = Date.now() / 1000;
}

export function chances() {
  return pairs(ui.state.chances);
}

export function toneOf(prize) {
  const color = prize?.kind === "nothing" ? "#5a6072" : rarityOf(ui.rarities, prize?.rarity).color;
  return CSS.supports("color", color) ? color : "#8b93a7";
}

export function isBig(prize) {
  return prize?.kind !== "nothing" && (prize?.rarity ?? 1) >= rankOf(ui.rarities, ui.big);
}

export function numbers(state) {
  ui.state = state;
  tick();
  ui.since = ui.clock;
}

export function load(msg) {
  for (const key of ["set", "title", "tab", "images", "vehicles", "big"]) ui[key] = msg[key];
  ui.held = msg.held ?? {};
  ui.tabs = msg.tabs ?? [];
  ui.options = msg.options ?? {};
  ui.idle = msg.idle ?? null;
  ui.time = msg.time ?? null;
  ui.icons = msg.icons ?? {};
  ui.customs = msg.customs ?? {};
  ui.rarities = msg.rarities ?? [];
  if (ui.set.kind !== "pick" && msg.state.closed?.length) ui.set.prizes = ui.set.prizes.filter((p) => !msg.state.closed.includes(p.id));
  if (msg.locale) ui.locale = msg.locale;
  ui.phase = "rest";
  ui.results = [];
  ui.picks = [];
  ui.holding = false;
  ui.message = null;
  numbers(msg.state);
}

export function say(text, kind = "info") {
  clearTimeout(messageTimer);
  ui.message = { text, kind, serial: ++serial };
  messageTimer = setTimeout(() => (ui.message = null), 6000);
}

export function warn(left) {
  clearTimeout(messageTimer);
  ui.message = { text: fill(t("idle_soon"), left), kind: "warning", idle: true, serial: 0 };
}

export function calm() {
  if (ui.message?.idle) ui.message = null;
}
