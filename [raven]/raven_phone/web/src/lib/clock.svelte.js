import { send } from "./nui.js";
import { nextRing, passed } from "./rules.js";
import { buzz, hush, ringOn } from "./sound.js";
import { phone, t, tellNear, vibrates } from "./phone.svelte.js";

export const clock = $state({ alarms: [], timers: [], watch: { from: null, gone: 0, laps: [] } });

let due = new Map();
let ticker = null;
let ringTimer = null;
let lastCity = null;
let turn = 0;

const plan = () => {
  due = new Map();
  for (const a of clock.alarms) if (a.on && !a.city) due.set(a.id, a.snooze > Date.now() ? a.snooze : nextRing(a, Date.now()));
  const busy = due.size > 0 || clock.timers.some((v) => v.ends) || clock.alarms.some((a) => a.on && a.city && a.snooze);
  if (busy && !ticker) ticker = setInterval(look, 1000);
  if (!busy) {
    clearInterval(ticker);
    ticker = null;
  }
  send("watch", { on: clock.alarms.some((a) => a.on && a.city) });
};

export function keep() {
  send("keep", { name: "clock", value: JSON.stringify({ alarms: clock.alarms, timers: clock.timers, watch: clock.watch }) });
  plan();
}

function silence() {
  phone.ring = null;
  phone.peek = phone.tone === "in";
  clearTimeout(ringTimer);
  hush();
  tellNear("alarm");
}

export function load(text) {
  // Nothing of the last character rings on, and nothing is kept: it would be written to the new one
  turn += 1;
  if (phone.ring) silence();
  let saved = {};
  try {
    saved = JSON.parse(text || "{}");
  } catch {}
  clock.alarms = Array.isArray(saved.alarms) ? saved.alarms : [];
  // A timer that ended while nobody was here is over, it does not ring days later
  clock.timers = (Array.isArray(saved.timers) ? saved.timers : []).filter((v) => !v.ends || v.ends > Date.now());
  clock.watch = saved.watch || { from: null, gone: 0, laps: [] };
  lastCity = null;
  plan();
}

export function stopRing(snooze = false) {
  const ring = phone.ring;
  silence();
  if (!ring) return;
  const alarm = clock.alarms.find((a) => a.id === ring.id);
  if (alarm) {
    alarm.snooze = snooze ? Date.now() + phone.cfg.alarm.snooze * 60000 : 0;
    if (!snooze && !alarm.days) alarm.on = false;
  }
  keep();
}

async function ring(value) {
  const mine = turn;
  const { yes } = await send("canRing");
  if (mine !== turn) return;
  if (yes === false) {
    const alarm = clock.alarms.find((a) => a.id === value.id);
    if (alarm && !alarm.days) alarm.on = false;
    return keep();
  }
  if (phone.ring) stopRing();
  phone.ring = value;
  if (!phone.shown) phone.peek = true;
  ringOn(phone.cfg.tones.rings, phone.settings?.ring, Math.max(phone.device.volume, 15));
  if (vibrates()) buzz(phone.cfg.vibrate, true);
  if (!phone.settings?.silent) tellNear("alarm", phone.settings?.ring || phone.cfg.defaults.ring);
  clearTimeout(ringTimer);
  ringTimer = setTimeout(() => stopRing(), phone.cfg.alarm.ring * 1000);
}

const ringAlarm = (a) => {
  a.snooze = 0;
  ring({ kind: "alarm", id: a.id, title: a.label || t("alarm"), at: a.at, city: a.city });
};

function look() {
  const now = Date.now();
  for (const a of clock.alarms) {
    if (!a.on) continue;
    if (a.city) {
      if (a.snooze && now >= a.snooze) ringAlarm(a);
      continue;
    }
    const at = due.get(a.id);
    if (!at || now < at) continue;
    due.set(a.id, null);
    // The computer slept through it
    if (now - at < 120000) ringAlarm(a);
    else plan();
  }
  for (const v of clock.timers) {
    if (!v.ends || now < v.ends) continue;
    clock.timers = clock.timers.filter((x) => x !== v);
    ring({ kind: "timer", id: v.id, title: v.label || t("timer_over"), total: v.total });
    keep();
  }
}

export function cityMinute(minute) {
  for (const a of clock.alarms) if (a.on && a.city && passed(a.at, lastCity, minute)) ringAlarm(a);
  lastCity = minute;
}
