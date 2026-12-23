import { test } from "node:test";
import assert from "node:assert/strict";
import { byDay, canPay, fill, haveOf, lettersOf, mayChange, mayRemove, nameOk, pageOf, pagesOf } from "../src/lib/vaults.js";

const t = { hist_today: "Today", hist_yesterday: "Yesterday" };
const info = (more = {}) => ({ rights: { put: true, take: true, history: true, manage: false }, ...more });

test("a vault without anything special has no tabs", () => {
  assert.deepEqual(pagesOf({}), []);
  assert.deepEqual(pagesOf({ info: info({ rights: {} }) }), []);
  assert.deepEqual(
    pagesOf({ info: info({ share: { offer: 15 }, levels: [{}], rename: { least: 2, most: 24 } }) }).map((p) => p.name),
    ["items", "history", "people", "upgrade", "settings"],
  );
});

test("a page the vault does not have shows the items", () => {
  assert.equal(pageOf({ page: "history", info: info() }), "history");
  assert.equal(pageOf({ page: "people", info: info() }), "items");
  assert.equal(pageOf({ page: "history" }), "items");
  assert.equal(pageOf(null), "items");
});

test("using a vault for crafting is a right of its own", () => {
  const share = { offer: 31 };
  assert.equal(mayChange(info({ mine: true, share }), { rights: 0 }, 16), true);
  assert.equal(mayChange(info({ rights: { take: true, manage: true }, share }), { rights: 0 }, 16), false);
  assert.equal(mayChange(info({ rights: { craft: true, manage: true }, share }), { rights: 0 }, 16), true);
});

test("only the owner hands out managing or touches those who manage", () => {
  const share = { offer: 15 };
  const owner = info({ mine: true, share });
  const manager = info({ rights: { put: true, manage: true }, share });
  assert.equal(mayChange(owner, { rights: 15 }, 8), true);
  assert.equal(mayChange(manager, { rights: 0 }, 1), true);
  assert.equal(mayChange(manager, { rights: 1 }, 2), false, "they can not take themselves");
  assert.equal(mayChange(manager, { rights: 2 }, 2), true, "taking it away is fine");
  assert.equal(mayChange(manager, { rights: 1 }, 8), false);
  assert.equal(mayChange(manager, { rights: 9 }, 2), false);
  assert.equal(mayChange(info({ share }), { rights: 1 }, 2), false);
  assert.equal(mayChange(info({ mine: true, share: { offer: 3 } }), { rights: 1 }, 4), false);
  assert.equal(mayRemove(manager, { rights: 9 }), false);
  assert.equal(mayRemove(manager, { rights: 1 }), true);
  assert.equal(mayRemove(manager, { rights: 1, me: true }), false);
});

test("a price is compared with what is in the bag now", () => {
  const bag = [{ type: "accounts", name: "money", count: 100 }, { type: "items", name: "wood", count: 2 }, { type: "weapon", name: "WEAPON_BAT", count: 0 }];
  assert.equal(haveOf(bag, { kind: "items", name: "wood", have: 9 }), 2);
  assert.equal(haveOf(bag, { kind: "items", name: "stone", have: 9 }), 0);
  assert.equal(haveOf(bag, { kind: "weapon", name: "WEAPON_BAT" }), 1);
  assert.equal(haveOf(bag, { kind: "accounts", name: "bank", have: 70 }), 70, "not shown in the bag");
  assert.equal(canPay(bag, [{ kind: "accounts", name: "money", count: 100 }, { kind: "items", name: "wood", count: 2 }]), true);
  assert.equal(canPay(bag, [{ kind: "items", name: "wood", count: 3 }]), false);
  assert.equal(canPay(bag, []), true);
});

test("a name counts letters like the server", () => {
  assert.equal(lettersOf("  ตู้   บ้าน "), 8);
  assert.equal(lettersOf("~r~<b>"), 2);
  const rules = { least: 2, most: 5 };
  assert.equal(nameOk("", rules), true);
  assert.equal(nameOk("a", rules), false);
  assert.equal(nameOk("abcde", rules), true);
  assert.equal(nameOk("abcdef", rules), false);
});

test("lines are grouped by day, the newest first", () => {
  const at = (d, h) => Math.floor(new Date(2026, 11, d, h).getTime() / 1000);
  const days = byDay([{ n: 3, at: at(23, 9) }, { n: 2, at: at(23, 1) }, { n: 1, at: at(22, 23) }, { n: 0, at: at(20, 5) }], at(23, 12), t);
  assert.deepEqual(days.map((d) => [d.day, d.rows.length]), [["Today", 2], ["Yesterday", 1], ["20/12/2026", 1]]);
});

test("texts take their values in order", () => {
  assert.equal(fill("%d to %d letters", 2, 24), "2 to 24 letters");
  assert.equal(fill("From %s", "$& Co"), "From $& Co");
});
