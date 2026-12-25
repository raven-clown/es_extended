import { test } from "node:test";
import assert from "node:assert/strict";
import { afford, entryLabel, faceOf, held, iconOf, matches, opensOn, primary, rewards, stateOf, ticketsFirst, toneOf } from "../src/lib/offers.js";
import { countOf, fullOf, initial, msOf, span } from "../src/lib/format.js";

const scrap = { t: "item", name: "scrap", count: 50 };
const tickets = { t: "tickets", name: "tickets", count: 3 };
const cash = { t: "account", name: "money", count: 9000 };
const water = { t: "item", name: "water", count: 1 };
const offer = { id: "a", kind: "trade", trade: "trade", label: "Scrap", give: [scrap], get: [tickets] };
const view = { have: { scrap: 120 }, labels: { scrap: "Scrap" }, accounts: {}, gang: { name: "Hawks", tickets: 40 } };

test("tickets count for the gang and are never money", () => {
  assert.equal(held(view, tickets), 40);
  assert.equal(held({ accounts: { tickets: 5 } }, tickets), 0);
  assert.equal(countOf(tickets)(1200), "1,200");
  assert.equal(countOf(cash)(1200), "$1,200");
  assert.equal(countOf(scrap)(1200), "1,200");
  assert.equal(fullOf(tickets, 3), undefined);
  assert.equal(fullOf(scrap, 3), undefined);
  assert.equal(fullOf(cash, 2500000), "$2,500,000");
});

test("tickets have a sign, a name and the plain colour", () => {
  const accounts = { money: { label: "Cash", icon: "cash" } };
  assert.equal(iconOf(tickets, accounts), "ticket");
  assert.equal(iconOf(cash, accounts), "cash");
  assert.equal(iconOf(scrap, accounts), null);
  assert.equal(entryLabel(tickets, view, accounts, "Gang tickets"), "Gang tickets");
  assert.equal(entryLabel(scrap, view, accounts, "Gang tickets"), "Scrap");
  assert.equal(toneOf(tickets), "text");
});

test("the small ticket shows what is handed in, and tickets come before other rewards", () => {
  assert.equal(primary(offer), scrap);
  assert.deepEqual(faceOf({ trade: "trade", give: [cash, scrap], get: [water, tickets] }), { pic: scrap, main: tickets, more: [water] });
  assert.deepEqual(faceOf({ trade: "buy", give: [cash], get: [water] }), { pic: water, main: cash, more: [] });
  assert.deepEqual(rewards(offer), { main: tickets, more: [] });
  assert.deepEqual(rewards({ get: [cash, water, tickets] }), { main: tickets, more: [cash, water] });
  assert.deepEqual(rewards({ get: [cash, water] }), { main: cash, more: [water] });
});

test("offers with tickets come first and the rest keeps its order", () => {
  const sell = { id: "s", get: [cash] };
  const mixed = { id: "m", get: [cash, tickets] };
  const buy = { id: "b", get: [water] };
  assert.deepEqual(ticketsFirst([sell, offer, buy, mixed]).map((o) => o.id), ["a", "m", "s", "b"]);
});

test("the page opens on a ticket offer that works, or on the first one with its reason", () => {
  const locked = { ...offer, id: "l", locked: "Your rank cannot earn tickets" };
  const sell = { id: "s", give: [{ ...scrap, count: 1 }], get: [cash] };
  assert.equal(opensOn([locked, offer, sell], view, true).id, "a");
  assert.equal(opensOn([locked, sell], view, true).id, "l");
  assert.equal(opensOn([sell], view, true).id, "s");
  assert.equal(opensOn([locked, sell], view, false).id, "s");
  assert.equal(opensOn([], view, true), null);
});

test("a ticket offer is ready by what the player holds, and locked without the right", () => {
  assert.equal(afford(offer, view), 2);
  assert.equal(stateOf(offer, view), "ok");
  assert.equal(stateOf({ ...offer, locked: "Your rank cannot earn tickets" }, view), "locked");
});

test("a countdown takes its units from the texts", () => {
  const thai = { time_d: "%s วัน", time_h: "%s ชม.", time_m: "%s นาที", time_s: "%s วินาที" };
  const english = { time_d: "%sd", time_h: "%sh", time_m: "%sm", time_s: "%ss" };
  assert.equal(span(6960, (k) => english[k]), "1h 56m");
  assert.equal(span(90061, (k) => english[k]), "1d 1h");
  assert.equal(span(6960, (k) => thai[k]), "1 ชม. 56 นาที");
  assert.equal(span(125, (k) => thai[k]), "2 นาที");
  assert.equal(span(-3, (k) => thai[k]), "0 วินาที");
});

test("a time from the styles is read in ms, also when the build wrote it in seconds", () => {
  assert.equal(msOf("250ms"), 250);
  assert.equal(msOf(" .15s"), 150);
  assert.equal(msOf("1s"), 1000);
  assert.ok(Number.isNaN(msOf("")));
});

test("without a picture the first letter stands there, in Thai the first consonant", () => {
  assert.equal(initial("scrap"), "S");
  assert.equal(initial("เศษเหล็ก"), "ศ");
  assert.equal(initial("แบตเตอรี่"), "บ");
  assert.equal(initial("ลวด"), "ล");
  assert.equal(initial(" "), "?");
  assert.equal(initial("เ"), "เ");
});

test("the search finds ticket offers by the name of tickets", () => {
  assert.equal(matches(offer, "gang tick", view, "Gang tickets"), true);
  assert.equal(matches({ ...offer, get: [water] }, "gang tick", view, "Gang tickets"), false);
});
