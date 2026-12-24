import { account, bank } from "./bank.svelte.js";
import { shape } from "./money.js";
import { ask } from "./nui.js";
import { nameOf } from "./people.svelte.js";
import { can, installedApps, notify, number, openApp, phone, say, t } from "./phone.svelte.js";

// What somebody nearby holds out, and what became of the own offers: { [id]: true or false }
export const share = $state({ offer: null, answers: {} });
let timer;

export function forgetShare() {
  clearTimeout(timer);
  Object.assign(share, { offer: null, answers: {} });
}

export const readCard = ([what, value, name, picture, format, amount]) => ({ what, value, name: name || "", picture: picture || null, format: format || "", amount: amount || null });
export const cardNumber = (card) => (card.what === "contact" ? number(card.value) : shape(card.value, card.format || bank.format));
export const cardName = (card) => (card.what === "contact" ? nameOf(card.value, card.name) : card.name);

export const canPay = () => can("transfer") && installedApps().some((app) => app.id === "bank");

// A contact goes to the contacts and an account to the bank, both ask once more there
export function accept(card) {
  if (card.what === "contact") return openApp("contacts", { page: "add", data: { number: card.value, name: card.name } });
  return openApp("bank", { page: "pay", data: { account: card.value, name: card.name, picture: card.picture, amount: card.amount } });
}

export function answer(yes) {
  const { id } = share.offer;
  clearTimeout(timer);
  share.offer = null;
  phone.notices = phone.notices.filter((n) => n.tag !== "share");
  ask("share", "reply", id, yes);
}

export function onShare([what, id, ...rest], has) {
  if (what === "answer") share.answers[id] = rest[0];
  else if (what === "taken") say(t("share_scanned", id || t("share_somebody")));
  else if (what === "offer" && has) {
    const [name, picture, raw, wait] = rest;
    const card = readCard(raw);
    clearTimeout(timer);
    share.offer = { id, name: name || t("share_somebody"), picture: picture || null, card };
    timer = setTimeout(() => {
      share.offer = null;
      phone.notices = phone.notices.filter((n) => n.tag !== "share");
    }, wait * 1000);
    if (phone.shown && !phone.locked) return;
    const app = card.what === "contact" ? "contacts" : "bank";
    notify({ app, tag: "share", title: t(`share_gives_${card.what}`, share.offer.name), text: [cardName(card), card.what === "contact" ? number(card.value) : account(card.value)].filter(Boolean).join("  "), face: { name: name || "", picture: picture || null } });
  }
}
