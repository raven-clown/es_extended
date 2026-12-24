import { bank, canPay, whyText } from "./bank.svelte.js";
import { ask, send } from "./nui.js";
import { phone, t } from "./phone.svelte.js";
import { restOf } from "./rules.js";

// The shops this player pinned. rows is null until the server was asked: { id, name, account, price, until }
export const shops = $state({ most: 0, hours: [], rows: null, failed: null });
// While the player chooses a place in the game. waits lasts until the phone is back
export const aim = $state({ on: false, ok: false, waits: false });
let turn = 0;

export function forgetShops() {
  turn += 1;
  Object.assign(shops, { most: 0, hours: [], rows: null, failed: null });
  Object.assign(aim, { on: false, ok: false });
}

export const canShop = () => phone.shops && canPay() && bank.typed;
const MONEY = ["shop_price", "bank_most"];
const textOf = (why, extra) => (why === "shop_name" ? t(why, phone.cfg.shops.name) : MONEY.includes(why) ? whyText(why, extra) : t(why, extra ?? ""));
const read = ([id, name, account, price, left]) => ({ id, name, account, price: price || null, until: Date.now() + left * 1000 });

export async function loadShops() {
  const mine = turn;
  const { value, why, extra } = await ask("shop", "mine");
  if (mine !== turn) return;
  if (why) return (shops.failed = textOf(why, extra));
  const [most, hours, rows] = value;
  Object.assign(shops, { most, hours: Array.isArray(hours) ? hours : [], rows: (Array.isArray(rows) ? rows : []).map(read), failed: null });
}

// The phone goes away, the player looks at a place and the phone comes back with it. null when they changed their mind
async function choose() {
  aim.waits = true;
  const spot = await send("aim");
  aim.waits = false;
  return typeof spot?.x === "number" ? [spot.x, spot.y, spot.z] : null;
}

async function settle(request) {
  const mine = turn;
  const { value, why, extra } = await request();
  if (mine !== turn) return { why: "gone", text: "" };
  if (why) {
    // It may be there without this phone having heard of it
    if (["shop_gone", "shop_most", "no_answer", "failed"].includes(why)) loadShops();
    return { why, text: textOf(why, extra) };
  }
  const row = read(value);
  shops.rows = shops.rows.some((r) => r.id === row.id) ? shops.rows.map((r) => (r.id === row.id ? row : r)) : [...shops.rows, row];
  return { row };
}

export async function pinShop({ name, account, price, hours }) {
  const spot = await choose();
  return spot ? settle(() => ask("shop", "put", ...spot, name, account, price, hours)) : { away: true };
}
export async function moveShop(id) {
  const spot = await choose();
  return spot ? settle(() => ask("shop", "move", id, ...spot)) : { away: true };
}
export const changeShop = (id, { name, account, price }) => settle(() => ask("shop", "change", id, name, account, price));

export async function endShop(id) {
  const { why, extra } = await ask("shop", "drop", id);
  if (why && why !== "shop_gone") return { why, text: textOf(why, extra) };
  if (shops.rows) shops.rows = shops.rows.filter((r) => r.id !== id);
  return {};
}

// The shops close enough to pay at. The game draws the dots of all that are around
export async function shopsNear() {
  const { value } = await ask("shop", "scan");
  return (Array.isArray(value) ? value : []).map(([id, name, price]) => ({ by: "shop", place: id, name, amount: price || null }));
}
export const endScan = () => send("scanned");

export function leftText(until) {
  const [hours, minutes] = restOf(until - phone.now);
  if (!hours) return t("shop_minutes", minutes);
  return minutes ? t("shop_time", hours, minutes) : t("shop_hour", hours);
}
