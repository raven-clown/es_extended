import { ask } from "./nui.js";
import { placeTo } from "./chats.svelte.js";
import { phone, say, services, t } from "./phone.svelte.js";
import { digits } from "./rules.js";

// The services of the city as a list everybody has. places are the ones with somebody on duty, null as long as nobody said it
const staff = $state({ places: null, sending: null });
const FRESH_MS = 5000;
let asked = 0;

export const label = (s) => t(`service_${s.name}`);
export const sending = () => staff.sending;
// true, false or null when it is not known
export const onDuty = (s) => staff.places && staff.places.includes(phone.cfg.services.indexOf(s) + 1);

export function find(text) {
  const words = text.trim().toLowerCase();
  const number = digits(words);
  return services().filter((s) => !words || label(s).toLowerCase().includes(words) || (number && s.number.includes(number)));
}

export async function loadStaff() {
  if (!phone.cfg.status || Date.now() - asked < FRESH_MS) return;
  asked = Date.now();
  const { value, why } = await ask("self", "duty");
  if (!why) staff.places = Array.isArray(value) ? value : [];
}

export async function sendPlace(s) {
  if (staff.sending) return;
  staff.sending = s.number;
  const sent = await placeTo(s.number);
  staff.sending = null;
  if (sent) say(t("service_placed"));
}
