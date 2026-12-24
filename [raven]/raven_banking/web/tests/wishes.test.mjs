import assert from "node:assert/strict";
import { test } from "node:test";
import { called, listOf, pinnedAfter } from "../src/lib/recipients.js";
import { holder } from "../src/lib/hold.js";
import { reached, sureWay, touched } from "../src/lib/rules.js";

const may = { number: 1, text: "1-1", name: "May K." };
const theo = { number: 2, text: "2-2", name: "Theo W." };

test("somebody pinned is not in the other groups again, and an empty group has no title", () => {
  const list = listOf({ favorites: [may], nearby: [may, theo], own: [], recent: [theo, may] });
  assert.deepEqual(list.map((entry) => entry.title ?? entry.row.number), ["favorites", 1, "nearby", 2]);
  assert.equal(new Set(list.map((entry) => entry.key)).size, list.length);
  assert.deepEqual(listOf({}), []);
});

test("a nickname comes first and the real name stays under it", () => {
  assert.deepEqual(called(may, [{ ...may, nick: "Boss" }]), { pinned: true, title: "Boss", under: "May K., 1-1" });
  assert.deepEqual(called(may, []), { pinned: false, title: "May K.", under: "1-1" });
  assert.deepEqual(called({ number: 3, text: "3-3" }, null), { pinned: false, title: "3-3", under: "" });
});

test("pinning, renaming and taking off keep the order", () => {
  let pins = pinnedAfter([], may, "");
  pins = pinnedAfter(pins, theo, "Garage");
  assert.deepEqual(pins.map((row) => [row.number, row.nick]), [[1, undefined], [2, "Garage"]]);
  assert.deepEqual(pinnedAfter(pins, may, "Boss").map((row) => row.nick), ["Boss", "Garage"]);
  assert.equal(pinnedAfter(pins, theo, "")[1].nick, undefined);
  assert.deepEqual(pinnedAfter(pins, may, false).map((row) => row.number), [2]);
});

test("a large transfer needs the button or the PIN, own accounts only when the config says so", () => {
  const hold = { from: 1000, with: "hold", own: false };
  assert.equal(sureWay(false, 5000, false, true), null);
  assert.equal(sureWay(hold, 999, false, true), null);
  assert.equal(sureWay(hold, 1000, false, true), "hold");
  assert.equal(sureWay(hold, 1000, true, true), null);
  assert.equal(sureWay({ ...hold, own: true }, 1000, true, true), "hold");
  assert.equal(sureWay({ ...hold, with: "pin" }, 1000, false, true), "pin");
  assert.equal(sureWay({ ...hold, with: "pin" }, 1000, false, false), "hold");
});

const nap = (ms) => new Promise((done) => setTimeout(done, ms));

function pressed(go = true, wait = 5) {
  const did = [];
  const button = holder({
    seconds: () => 0.06,
    begin: async () => (did.push("begin"), await nap(wait), go),
    finish: async () => did.push("finish"),
    early: () => did.push("early"),
    show: (held, full) => (button.now = [held, full]),
  });
  return { button, did };
}

test("a held button sends once the time is up, and not when it was let go before", async () => {
  const a = pressed();
  a.button.press();
  a.button.press();
  await nap(110);
  assert.deepEqual([a.did, a.button.now], [["begin", "finish"], [false, false]]);
  const b = pressed();
  b.button.press();
  await nap(20);
  b.button.release();
  await nap(90);
  assert.deepEqual([b.did, b.button.now], [["begin", "early"], [false, false]]);
});

test("a held button of a window that closes sends nothing, also when the server answers late", async () => {
  for (const wait of [5, 40]) {
    const { button, did } = pressed(true, wait);
    button.press();
    await nap(20);
    button.stop();
    await nap(100);
    assert.deepEqual(did, ["begin"]);
  }
  const no = pressed(false);
  no.button.press();
  await nap(100);
  assert.deepEqual([no.did, no.button.now], [["begin"], [false, false]]);
});

test("only what was changed is saved", () => {
  assert.deepEqual([touched("all", "all"), touched("none", "all"), touched(0, 500), touched(0, 0)], [undefined, "none", 0, undefined]);
});

test("a goal is never shown as reached before it is", () => {
  assert.equal(reached(500, 0), null);
  assert.equal(reached(undefined, 500), null);
  assert.deepEqual(reached(9999, 10000), { part: 0.9999, percent: 99, done: false });
  assert.deepEqual(reached(20000, 10000), { part: 1, percent: 100, done: true });
  assert.deepEqual(reached(0, 10000), { part: 0, percent: 0, done: false });
});
