import { send, ask } from "./nui.js";
import { fill, NO_BANNER, NO_SOUND, NO_TEXT, OFF, isInstalled, isQuiet, jobOk, layout, showNumber, within } from "./rules.js";
import { ms, setMotion } from "./motion.js";
import { buzz, hush, play } from "./sound.js";
import { HIDDEN, SILENT, STILL } from "./work.js";

const KEEP_OPEN = 3;

export const phone = $state({
  ready: false,
  booted: false,
  shown: false,
  peek: false,
  locked: true,
  code: false,
  app: null,
  opened: [],
  closing: null,
  origin: null,
  go: null,
  panel: null,
  edit: false,
  search: false,
  sheet: null,
  L: {},
  cfg: null,
  me: { uid: null, number: "", name: "", about: "", picture: null, named: null, code: null },
  settings: null,
  addons: [],
  // Whether a bank runs, without one there is no bank app
  bank: false,
  // Whether that bank has envelopes, null when nobody asked it yet
  wraps: false,
  // Whether there are bills, and which chats one can be sent to: { pair, group }
  dues: null,
  // Whether players set up shops here
  shops: false,
  job: null,
  // Places in cfg.services the server has jobs for, null as long as nobody said it
  services: null,
  badges: {},
  notices: [],
  banner: null,
  toast: null,
  ring: null,
  // What a call plays: "in", "knock" or "line", and whether one rings that shows itself
  tone: null,
  calls: false,
  light: false,
  now: Date.now(),
  city: { minute: null, length: 2000, weather: null, blackout: false, degrees: null },
  device: { size: 100, side: "right", volume: 60, brightness: 100 },
  refresh: 0,
  // Apps with something dark over the whole screen, the clock is white there
  over: {},
});

// What config.features.lua lets the phone do
export const can = (name) => phone.cfg.features[name] !== false;
export const t = (key, ...values) => fill(phone.L[key] ?? key, ...values);
// The services of the city this phone can reach
export const services = () => phone.cfg.services.filter((s, i) => (s.call || s.write) && (!phone.services || phone.services.includes(i + 1)));
export const serviceOf = (name) => services().find((s) => s.name === name);
export const number = (digits) => showNumber(digits, phone.cfg?.number || "");
export const pictureUrl = (name, small) => (name ? `${phone.cfg.pictures.files}/${name}${small ? "_s" : ""}.webp` : null);
export const wallUrl = (value, small) => (value?.startsWith("p:") ? pictureUrl(value.slice(2), small) : `./img/wall-${value || "wine"}.webp`);

const bankHere = () => phone.bank && phone.cfg.apps.some((app) => app.id === "bank" && app.enable !== false);
const duesHere = () => !!phone.dues && can("billing");
// Bills are a page of the bank app, and an app of their own where there is no bank
export const duesApp = () => (bankHere() ? "bank" : "bills");
const everyApp = $derived.by(() => {
  if (!phone.cfg) return [];
  const own = phone.cfg.apps.filter((app) => app.enable !== false && (app.id !== "calls" || phone.cfg.calls.enable) && (app.id !== "camera" || (phone.cfg.features.camera === true && phone.cfg.pictures.enable)) && (app.id !== "bank" || phone.bank) && (app.id !== "bills" || (duesHere() && !bankHere()))).map((app) => ({ ...app, builtin: true, label: t(`app_${app.id}`), about: t(`about_${app.id}`) }));
  return [...own, ...(phone.cfg.store ? phone.addons : [])].filter((app) => jobOk(app.jobs, phone.job));
});
const installed = $derived(phone.settings ? everyApp.filter((app) => isInstalled(app, phone.settings)) : []);
const byId = $derived(new Map(everyApp.map((app) => [app.id, app])));
const places = $derived(phone.settings ? layout({ ...phone.settings, widgets: phone.settings.widgets && can("widgets") }, installed.map((app) => app.id)) : { dock: [], pages: [[]] });
const minuteNow = $derived.by(() => {
  const d = new Date(phone.now);
  return d.getHours() * 60 + d.getMinutes();
});
const dark = $derived.by(() => {
  const theme = phone.settings?.theme;
  return theme === "auto" ? !within(minuteNow, 360, 1080) : theme !== "light";
});
const quietNow = $derived(phone.settings && can("quiet") ? isQuiet(phone.settings.quiet, phone.now) : false);

export const apps = () => everyApp;
export const installedApps = () => installed;
export const appById = (id) => byId.get(id);
export const place = () => places;
export const realMinute = () => minuteNow;
export const isDark = () => dark;
export const quiet = () => quietNow;
// phone.now stands still while the phone is put away
export const quietAt = (now = Date.now()) => !!phone.settings && can("quiet") && isQuiet(phone.settings.quiet, now);

let toastTimer;
export function say(text, bad = false) {
  phone.toast = { text, bad, id: Math.random() };
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => (phone.toast = null), bad ? 3600 : 1800);
}
export const complain = (why, ...values) => say(t(why, ...values), true);

// Every request says by itself what went wrong
export async function request(event, what, ...args) {
  const { value, why } = await ask(event, what, ...args);
  if (why) {
    complain(why, why === "name_bad" ? phone.cfg.limits.profileName : "");
    return null;
  }
  return value;
}

let saveTimer;
let unsaved = false;
async function saveSettings() {
  unsaved = false;
  const mine = phone.me.uid;
  const { why } = await ask("self", "settings", JSON.stringify(phone.settings));
  if (!why || !phone.booted || phone.me.uid !== mine) return;
  complain(why === "settings_big" ? why : "not_saved");
  if (why !== "settings_big" && !unsaved) {
    unsaved = true;
    saveTimer = setTimeout(saveSettings, 5000);
  }
}

// The character is gone, what was not saved yet must not go to the next one
export function dropUnsaved() {
  clearTimeout(saveTimer);
  unsaved = false;
}

export function change(values) {
  Object.assign(phone.settings, values);
  clearTimeout(saveTimer);
  unsaved = true;
  saveTimer = setTimeout(saveSettings, 800);
}

let deviceTimer;
export function changeDevice(values) {
  Object.assign(phone.device, values);
  clearTimeout(deviceTimer);
  deviceTimer = setTimeout(() => send("keep", { name: "device", value: JSON.stringify(phone.device) }), 400);
}

export const arrange = (next) => change({ dock: next.dock, pages: next.pages.filter((page, i) => page.length || i === 0) });

export function openApp(id, { from = null, page = null, data = null } = {}) {
  const app = byId.get(id);
  if (!app || !installed.includes(app)) return false;
  phone.panel = null;
  phone.search = false;
  phone.edit = false;
  phone.closing = null;
  phone.origin = from;
  phone.go = page || data ? { id, page, data, seq: Math.random() } : null;
  if (phone.app !== id) {
    if (phone.app) send("appEvent", { id: phone.app, on: false });
    phone.opened = [...phone.opened.filter((v) => v !== id), id].slice(-KEEP_OPEN);
    phone.app = id;
    send("appEvent", { id, on: true });
  }
  phone.notices = phone.notices.filter((n) => n.app !== id);
  return true;
}

export function goHome() {
  phone.sheet = null;
  phone.panel = null;
  phone.edit = false;
  phone.search = false;
  if (!phone.app) return;
  send("appEvent", { id: phone.app, on: false });
  phone.closing = phone.app;
  phone.app = null;
  setTimeout(() => (phone.closing = null), ms("app") + 20);
}

let after = null;
export function lockPhone() {
  after = null;
  phone.locked = true;
  phone.code = false;
  phone.panel = null;
  phone.sheet = null;
}

export function unlock(then = null) {
  after = then || after;
  phone.panel = null;
  if (phone.me.code) {
    phone.code = true;
    return;
  }
  opened();
}

export function opened() {
  phone.code = false;
  phone.locked = false;
  const run = after;
  after = null;
  run?.();
}
export function stayLocked() {
  phone.code = false;
  after = null;
}

// Opens an app from anywhere, also from the lock screen
export function visit(id, how) {
  const run = () => openApp(id, how);
  if (phone.locked) unlock(run);
  else run();
}

export function install(app) {
  if (app.preinstalled) change({ gone: phone.settings.gone.filter((id) => id !== app.id), away: phone.settings.away.filter((id) => id !== app.id) });
  else change({ apps: [...phone.settings.apps.filter((id) => id !== app.id), app.id], away: phone.settings.away.filter((id) => id !== app.id) });
}

export function uninstall(app) {
  if (app.keep) return;
  phone.opened = phone.opened.filter((id) => id !== app.id);
  if (app.preinstalled) change({ gone: [...phone.settings.gone, app.id] });
  else change({ apps: phone.settings.apps.filter((id) => id !== app.id) });
}

export const hide = (id) => change({ away: [...phone.settings.away, id] });
export const unhide = (id) => change({ away: phone.settings.away.filter((v) => v !== id) });

export const applyMotion = () => setMotion(phone.cfg.motion, phone.settings?.still === true);

export function vibrates() {
  const how = phone.settings?.vibrate;
  return phone.cfg.vibrate.enable && (how === "always" || (how === "silent" && phone.settings.silent));
}

// People nearby hear what is loud here: kind is "call", "alarm" or "ping". Without a tone it is quiet again
const PARTS = { call: "calls", alarm: "alarms", ping: "notices" };
const told = new Set();
export function tellNear(kind, tone = null) {
  const { around } = phone.cfg;
  if (tone && around.enable && around[PARTS[kind]] && phone.settings?.around !== false && phone.device.volume > 0) {
    if (kind !== "ping") told.add(kind);
    send("loud", { kind, tone, volume: phone.device.volume });
  } else if (told.delete(kind)) send("loud", { kind, off: true });
}

let bannerTimer;
let peekTimer;
export function notify(value) {
  if (!phone.settings && phone.booted) return;
  const mute = phone.settings?.mute[value.app] || 0;
  // What is off for a notification about work, on top of what is off for the app
  const work = value.work || 0;
  if (mute & OFF || work & OFF) return;
  const notice = { ...value, id: Math.random(), at: Date.now(), hidden: (mute & NO_TEXT) > 0 };
  phone.notices = [notice, ...phone.notices.filter((n) => !value.tag || n.tag !== value.tag)].slice(0, phone.cfg.notices.keep);
  if (quietAt() && !phone.settings.quiet.apps.includes(value.app)) return;
  if (!(mute & NO_SOUND) && !value.silent && !phone.tone && !phone.ring) {
    if (vibrates() && !(work & STILL)) buzz(phone.cfg.vibrate);
    if (!phone.settings?.silent && !(work & SILENT)) {
      play(phone.cfg.tones.pings, phone.settings?.ping, phone.device.volume);
      tellNear("ping", phone.settings?.ping);
    }
  }
  if (mute & NO_BANNER || work & HIDDEN || (phone.shown && phone.locked)) return;
  if (!phone.shown && (!phone.cfg.notices.peek || phone.settings?.peek === false)) return;
  phone.banner = notice;
  clearTimeout(bannerTimer);
  bannerTimer = setTimeout(() => (phone.banner = null), phone.cfg.notices.duration);
  if (!phone.shown) {
    phone.peek = true;
    clearTimeout(peekTimer);
    peekTimer = setTimeout(() => (phone.peek = !!phone.ring || phone.calls), phone.cfg.notices.duration - 200);
  }
}

export function openNotice(notice) {
  phone.banner = null;
  phone.notices = phone.notices.filter((n) => n.id !== notice.id);
  visit(notice.app, { page: notice.page, data: notice.data });
}

export function putAway() {
  phone.sheet = null;
  document.activeElement?.blur?.();
  if (!phone.ring && !phone.tone) hush();
  send("close");
}

export function darkens(node, id) {
  phone.over[id] = (phone.over[id] || 0) + 1;
  return { destroy: () => (phone.over[id] -= 1) };
}

export const setLight = (on) => {
  phone.light = on;
  send("light", { on });
};
