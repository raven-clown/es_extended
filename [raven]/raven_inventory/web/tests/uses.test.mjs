import { test } from "node:test";
import assert from "node:assert/strict";
import { actionAllowed, boundOf, expiryOf, favOf, fillIn, hidesCount, imagesOf, isBlocked, keyOf, nameOf, nextPiece, patchList, priceText, rarityOf, sortItems } from "../src/lib/items.js";
import { allOf } from "../src/lib/moves.js";
import { haveOf } from "../src/lib/vaults.js";

const PIECES = {
  can__0_5: { base: "can", tier: 0, left: 5, max: 5, pictures: ["can"] },
  can__0_2: { base: "can", tier: 0, left: 2, max: 5, pictures: ["can"] },
  can__0_0: { base: "can", tier: 0, left: 0, max: 5, pictures: ["can_empty", "can"] },
  can__1_1: { base: "can", tier: 1, left: 1, max: 9, pictures: ["can_big", "can"] },
};
const piece = (name, count = 1, more = {}) => ({ name, base: "can", label: "Can", count, type: "items", category: "work", ...more });
const plain = (name, count = 1) => ({ name, label: name, count, type: "items", category: "work" });

test("the configs know an item with uses by its main name", () => {
  const it = piece("can__0_2");
  assert.equal(nameOf(it), "can");
  assert.equal(nameOf(plain("bread")), "bread");
  assert.equal(actionAllowed({ actions: { items: { drop: { type: "blacklist", list: ["can"] } } } }, "drop", it), false);
  assert.equal(actionAllowed({ actions: { items: { drop: { type: "blacklist", list: ["bread"] } } } }, "drop", it), true);
  assert.equal(isBlocked({ items: { type: "whitelist", list: ["CAN"] } }, it), false);
  assert.equal(isBlocked({ items: { type: "blacklist", list: ["can"] } }, it), true);
  assert.equal(hidesCount({ noCount: { can: true } }, it), true);
  assert.deepEqual(rarityOf({ rarity: { items: { can: "rare" }, levels: { rare: { label: "Rare" } } } }, it), { label: "Rare" });
  assert.equal(expiryOf({ items: { can: 50 } }, it), 50);
  assert.deepEqual(boundOf({ items: { can: { give: false } } }, it), { give: false });
});

test("a piece shows its own picture and falls back to the main one", () => {
  const config = { imagePath: "p", imageExt: { can: "webp" } };
  assert.deepEqual(imagesOf(config, {}, PIECES, piece("can__0_0")), ["p/can_empty.png", "p/can.webp"]);
  assert.deepEqual(imagesOf(config, { can: "url" }, PIECES, piece("can__0_5")), ["url"]);
  assert.deepEqual(imagesOf(config, {}, PIECES, plain("bread")), ["p/bread.png"]);
  assert.deepEqual(imagesOf(config, {}, {}, { ...plain("bread"), image: "own" }), ["own"]);
});

test("a shortcut shows the piece that is used next and counts all of them", () => {
  const bag = [piece("can__0_5"), piece("can__0_0", 3), piece("can__0_2"), plain("bread", 9)];
  const next = nextPiece(bag, PIECES, "can");
  assert.equal(next.item.name, "can__0_2", "an empty one is not used while another has uses left");
  assert.equal(next.count, 5);
  assert.equal(nextPiece([piece("can__0_0", 3)], PIECES, "can").item.name, "can__0_0");
  const most = Object.fromEntries(Object.entries(PIECES).map(([name, p]) => [name, { ...p, most: true }]));
  assert.equal(nextPiece([...bag, piece("can__1_1")], most, "can").item.name, "can__1_1");
  assert.equal(nextPiece([...bag, piece("can__1_1")], PIECES, "can").item.name, "can__0_2");
  assert.deepEqual(nextPiece([], PIECES, "can"), { item: null, count: 0 });
});

test("the tile stays when one use is gone", () => {
  const list = [];
  patchList(list, [piece("can__0_5"), plain("bread", 2)]);
  const uid = list[0].uid;
  patchList(list, [piece("can__0_2")], [keyOf(piece("can__0_5"))]);
  assert.deepEqual(list.map((it) => it.name), ["can__0_2", "bread"]);
  assert.equal(list[0].uid, uid);
});

test("a piece that joins others like it leaves its own tile", () => {
  const list = [];
  patchList(list, [piece("can__0_5"), piece("can__0_2")]);
  patchList(list, [piece("can__0_2", 2)], [keyOf(piece("can__0_5"))]);
  assert.deepEqual(list.map((it) => [it.name, it.count]), [["can__0_2", 2]]);
});

test("two pieces that change at once keep a tile each", () => {
  const list = [];
  patchList(list, [piece("can__0_5"), piece("can__1_1")]);
  patchList(list, [piece("can__0_2"), piece("can__0_0")], [keyOf(piece("can__0_5")), keyOf(piece("can__1_1"))]);
  assert.deepEqual(list.map((it) => it.name).sort(), ["can__0_0", "can__0_2"]);
  assert.equal(new Set(list.map((it) => it.uid)).size, 2);
});

test("ordinary items come and go as before", () => {
  const list = [];
  patchList(list, [plain("bread"), plain("water")]);
  patchList(list, [plain("iron")], [keyOf(plain("bread"))]);
  assert.deepEqual(list.map((it) => it.name), ["water", "iron"]);
});

test("favorites are for the item and pieces lie together, the fullest first", () => {
  assert.equal(favOf(piece("can__0_2", 1, { slot: 2 })), "items::can");
  assert.equal(favOf(plain("bread")), "items::bread");
  const list = [piece("can__0_0"), piece("can__0_5"), piece("can__1_1"), piece("can__0_2"), plain("Axe")];
  assert.deepEqual(sortItems(list, {}, new Set(), PIECES).map((it) => it.name), ["Axe", "can__1_1", "can__0_5", "can__0_2", "can__0_0"]);
  assert.equal(sortItems(list, {}, new Set(["items::can"]), PIECES)[4].name, "Axe");
});

test("pieces with a tile each go together when everything is stored", () => {
  const go = { boxes: [{ id: "a", items: [] }], bound: {}, from: "primary", to: "second", favorites: [], rules: { items: true } };
  const list = [piece("can__0_5"), piece("can__0_5", 1, { slot: 2 }), piece("can__0_5", 1, { slot: 3 }), piece("can__0_2")];
  assert.deepEqual(allOf(list, go), [{ type: "items", name: "can__0_5", count: 3 }, { type: "items", name: "can__0_2", count: 1 }]);
  assert.deepEqual(allOf(list, { ...go, favorites: ["items::can"] }), []);
});

test("a price in the main name counts every piece", () => {
  assert.equal(haveOf([piece("can__0_5"), piece("can__0_0", 2), plain("bread")], { kind: "items", name: "can" }), 3);
});

test("what it costs is one line", () => {
  assert.equal(priceText([{ kind: "items", name: "iron", label: "Iron", count: 5 }, { kind: "items", name: "water", label: "Water", count: 1 }]), "5 Iron, Water");
  assert.match(priceText([{ kind: "accounts", name: "money", label: "Cash", count: 2500 }]), /2,500/);
  assert.equal(priceText(undefined), "");
  assert.equal(fillIn("%s of %s left", 3, "$&"), "3 of $& left");
});
