import { isMuted, rowOf } from "./chats.svelte.js";
import { ask } from "./nui.js";
import { complain, notify, phone, t } from "./phone.svelte.js";
import { clockText } from "./rules.js";

export const plans = $state({ list: null });
let turn = 0;
let going = false;

export function forgetPlans() {
  turn += 1;
  going = false;
  plans.list = null;
}

const read = ([id, owner, chat, title, note, at, remind, again, zone]) => ({ id, owner, chat: chat || null, title, note: note || "", at, remind, again, zone });

export async function loadPlans(again = false) {
  if (going || (plans.list && !again)) return;
  const mine = turn;
  going = true;
  const { value, why } = await ask("plan", "list");
  if (mine !== turn) return;
  going = false;
  if (why) return complain(why);
  plans.list = Array.isArray(value) ? value.map(read) : [];
}

// Somebody in a chat made one or changed it
let timer;
export function plansChanged() {
  if (!plans.list) return;
  clearTimeout(timer);
  timer = setTimeout(() => loadPlans(true), 400);
}

export async function savePlan(p) {
  const zone = -new Date(p.at * 1000).getTimezoneOffset();
  const { value, why } = await ask("plan", "save", p.id, p.chat, p.title, p.note, p.at, p.remind, p.again, zone);
  if (why) return complain(why), null;
  const done = read(value);
  plans.list = [...(plans.list || []).filter((v) => v.id !== done.id), done];
  return done;
}

export async function dropPlan(id) {
  const { why } = await ask("plan", "drop", id);
  if (why) return complain(why), false;
  plans.list = (plans.list || []).filter((v) => v.id !== id);
  return true;
}

export const mayChange = (p) => p.owner === phone.me.uid || (p.chat && rowOf(p.chat)?.admin === true);

export const hourOf = (at) => {
  const d = new Date(at * 1000);
  return clockText(d.getHours() * 60 + d.getMinutes(), phone.settings?.hour24 !== false);
};
export function dayOf(at, long = true) {
  const d = new Date(at * 1000);
  const gone = Math.round((new Date(at * 1000).setHours(0, 0, 0, 0) - new Date().setHours(0, 0, 0, 0)) / 86400000);
  if (gone === 0) return t("today");
  if (gone === 1) return t("tomorrow");
  return d.toLocaleDateString(t("date_locale"), long ? { weekday: "long", day: "numeric", month: "long" } : { weekday: "short", day: "numeric", month: "short" });
}
// Today only the time, another day that too
export const untilText = (ms) => (new Date(ms).toDateString() === new Date().toDateString() ? hourOf(ms / 1000) : `${dayOf(ms / 1000, false)} ${hourOf(ms / 1000)}`);
export function remindText(minutes) {
  if (minutes < 0) return t("remind_none");
  if (minutes === 0) return t("remind_now");
  if (minutes % 1440 === 0) return t("remind_days", minutes / 1440);
  return minutes % 60 === 0 ? t("remind_hours", minutes / 60) : t("remind_minutes", minutes);
}
export function longText(minutes) {
  if (minutes % 1440 === 0) return t("long_days", minutes / 1440);
  return minutes % 60 === 0 ? t("long_hours", minutes / 60) : t("long_minutes", minutes);
}
export const againText = (again) => t(`again_${again}`);

export function onPlan([id, title, at, chat], has) {
  if (!has) return;
  const row = chat ? rowOf(chat) : null;
  const soon = at * 1000 - Date.now() < 30000;
  notify({ app: "calendar", tag: `plan${id}`, page: "one", data: { id, at }, title, text: soon ? t("plan_now") : `${dayOf(at)} ${hourOf(at)}`, silent: !!row && isMuted(row) });
}
