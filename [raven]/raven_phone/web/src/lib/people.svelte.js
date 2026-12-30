import { ask } from "./nui.js";
import { complain, number as show, phone, t } from "./phone.svelte.js";

// The contacts, for every app that shows a number
export const people = $state({ list: null });
const byNumber = $derived(new Map((people.list || []).map((c) => [c.number, c])));

const read = ([num, name, note, picture, flags, shown, about, face]) => ({ number: num, name, note, picture: picture || null, star: (flags & 1) === 1, shown: shown || null, about: about || null, face: face || null });

let turn = 0;
let going = null;
export function loadPeople() {
  if (people.list) return Promise.resolve(true);
  const mine = turn;
  going ||= (async () => {
    const { value, why } = await ask("self", "contacts");
    if (mine !== turn) return false;
    going = null;
    if (why) return complain(why), false;
    people.list = Array.isArray(value) ? value.map(read) : [];
    return true;
  })();
  return going;
}

export function forgetPeople() {
  turn += 1;
  going = null;
  people.list = null;
}

export const personOf = (number) => byNumber.get(number);
const service = (number) => {
  const one = number && phone.cfg?.services.find((s) => s.number === number);
  return one ? t(`service_${one.name}`) : null;
};
export const nameOf = (number, shown) => byNumber.get(number)?.name || shown || service(number) || show(number) || t("call_unknown");
export const faceOf = (number, face) => byNumber.get(number)?.picture || face || byNumber.get(number)?.face || null;
