import { test } from "node:test";
import assert from "node:assert/strict";
import { afford, entryLabel, held, iconOf, matches, primary, rewards, stateOf, toneOf } from "../src/lib/offers.js";
import { countOf, fullOf } from "../src/lib/format.js";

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

test("the card shows what is handed in, and the tickets also next to other rewards", () => {
  assert.equal(primary(offer), scrap);
  assert.deepEqual(rewards(offer), { first: tickets, tickets: null, more: 0 });
  assert.deepEqual(rewards({ get: [cash, water, tickets] }), { first: cash, tickets, more: 1 });
  assert.deepEqual(rewards({ get: [cash, water] }), { first: cash, tickets: null, more: 1 });
});

test("a ticket offer is ready by what the player holds, and locked without the right", () => {
  assert.equal(afford(offer, view), 2);
  assert.equal(stateOf(offer, view), "ok");
  assert.equal(stateOf({ ...offer, locked: "Your rank cannot earn tickets" }, view), "locked");
});

test("the search finds ticket offers by the name of tickets", () => {
  assert.equal(matches(offer, "gang tick", view, "Gang tickets"), true);
  assert.equal(matches({ ...offer, get: [water] }, "gang tick", view, "Gang tickets"), false);
});
