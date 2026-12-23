import { mockLocale } from "./mock.js";
import { inGame } from "./nui.js";
import { fill, span } from "./format.js";
import { chanceOf, guaranteeOf, list, setCounter, vaultKey } from "./rules.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  aside: false,
  table: null,
  names: {},
  held: {},
  state: { counters: [], vaults: [], denied: [] },
  since: 0,
  clock: 0,
  vault: 0,
  run: null,
  result: null,
  message: null,
  locale: inGame ? {} : { ...mockLocale },
  images: "",
  icons: {},
  customs: {},
  search: 8,
});

const chosen = new Map();

let resultTimer = 0;
let messageTimer = 0;
let waitTimer = 0;
let serial = 0;

export function t(key) {
  return ui.locale[key] ?? key;
}

export function ctx() {
  return { held: ui.held, state: ui.state, vault: ui.vault, passed: Math.max(0, ui.clock - ui.since) };
}

export function wordsFor(status) {
  if (status.kind === "ready") return status.times > 1 ? fill(t("ready_times"), status.times) : t("ready");
  if (status.kind === "missing") return fill(t("missing"), status.missing);
  if (status.kind === "limited" || status.kind === "closed") return fill(t(status.kind), span(status.wait));
  return t(status.kind);
}

export function takeFrom(place) {
  ui.vault = place;
  chosen.set(ui.table.name, vaultKey(ui.state.vaults.find((v) => v.place === place)));
}

export function tick() {
  ui.clock = Date.now() / 1000;
}

export function load(msg) {
  ui.table = msg.table;
  ui.names = msg.names ?? {};
  ui.held = msg.held ?? {};
  ui.state = msg.state;
  tick();
  ui.since = ui.clock;
  const wanted = chosen.get(ui.table.name);
  ui.vault = (wanted && list(ui.state.vaults).find((v) => vaultKey(v) === wanted)?.place) || 0;
  if (msg.locale) ui.locale = msg.locale;
  if (typeof msg.images === "string") ui.images = msg.images;
  if (msg.icons) ui.icons = msg.icons;
  ui.customs = msg.customs ?? {};
  ui.search = msg.search ?? 8;
  ui.aside = false;
  ui.result = null;
  ui.message = null;
  clearTimeout(waitTimer);
  ui.run = msg.craft ? running(msg.craft) : null;
}

function running(craft) {
  const started = craft.passed != null;
  return { ...craft, waiting: false, started, from: started ? performance.now() - craft.passed : 0, results: [] };
}

export function wait(recipe, method, count) {
  ui.result = null;
  ui.message = null;
  ui.run = { recipe, method, count, round: 1, duration: 0, waiting: true, started: false, from: 0, results: [] };
  clearTimeout(waitTimer);
  waitTimer = setTimeout(() => ui.run?.waiting && refused(t("no_answer"), "error"), 6000);
}

export function refused(text, kind) {
  if (ui.run?.waiting) {
    clearTimeout(waitTimer);
    ui.run = null;
  }
  if (text) say(text, kind);
}

export function say(text, kind = "info") {
  clearTimeout(messageTimer);
  ui.message = { text, kind, serial: ++serial };
  messageTimer = setTimeout(() => (ui.message = null), 6000);
}

export function warn(left) {
  clearTimeout(messageTimer);
  ui.message = { text: fill(t("idle_soon"), left), kind: "warning", idle: true };
}

export function calm() {
  if (ui.message?.idle) ui.message = null;
}

export function started(craft) {
  clearTimeout(waitTimer);
  ui.result = null;
  ui.run = running(craft);
}

export function round(n) {
  if (!ui.run) return;
  ui.run.round = n;
  ui.run.started = true;
  ui.run.from = performance.now();
}

export function methodOf(run) {
  return ui.table?.recipes[run.recipe - 1]?.methods[run.method - 1] ?? null;
}

export function made(msg) {
  const run = ui.run;
  if (!run) return;
  const method = methodOf(run);
  run.started = false;
  run.results[run.round - 1] = msg.outcome;
  if (method?.guarantee && msg.points != null) setCounter(ui.state, method.guarantee.counter, msg.points);
  tick();
  for (const row of list(msg.counters)) setCounter(ui.state, row.counter, row.points, row.left > 0 ? row.left + ui.clock - ui.since : row.left);
  show({ recipe: run.recipe, method: run.method, outcome: msg.outcome }, run.round < run.count ? 1300 : 2600);
}

function show(result, ms = 2600) {
  clearTimeout(resultTimer);
  ui.result = { ...result, serial: ++serial };
  resultTimer = setTimeout(() => (ui.result = null), ms);
}

export function ended(msg) {
  const run = ui.run;
  clearTimeout(waitTimer);
  ui.run = null;
  if (run && msg.made + msg.failed > 1) show({ recipe: run.recipe, method: run.method, outcome: msg.made > 0 ? "success" : "failed", made: msg.made, total: msg.made + msg.failed });
}

export function stored(msg) {
  const vault = ui.state.vaults.find((v) => v.place === msg.place);
  if (vault) vault.held = msg.held;
}

export function chanceNow(method, boost) {
  return chanceOf(method, boost, guaranteeOf(ui.state, method)?.due ?? false);
}
