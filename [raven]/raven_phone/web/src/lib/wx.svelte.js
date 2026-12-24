import { ask } from "./nui.js";
import { phone, realMinute } from "./phone.svelte.js";
import { daysAhead, hoursAhead, warmth } from "./rules.js";

// The forecast, asked for when somebody looks at it
export const wx = $state({ data: null, asked: 0 });
let going = false;

export async function loadForecast(age = phone.cfg.weather.every * 60000) {
  if (going || Date.now() - wx.asked < age) return;
  going = true;
  const { value } = await ask("self", "forecast");
  going = false;
  wx.asked = Date.now();
  wx.data = value?.first ? value : null;
}

const skyName = (name) => phone.cfg.weather.types[name]?.sky || "cloud";
const list = $derived(wx.data ? hoursAhead(wx.data, skyName) : []);
const week = $derived(daysAhead(list, phone.now, phone.cfg?.weather.days ?? 7));
const type = $derived(phone.cfg?.weather.types[phone.city.weather]);

export const hours = () => list;
export const days = () => week;
export const nowType = () => type;
export const nowDegrees = () => phone.city.degrees ?? (type ? Math.round(warmth(type.low, type.high, realMinute())) : null);
// The coldest and the warmest of today, null while only the weather of now is known
export const today = () => (wx.data ? week[0] : phone.city.degrees == null && type ? { low: type.low, high: type.high } : null);
