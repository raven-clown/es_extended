import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as L from "../src/lib/logic.js";

const make = (more = {}) => ({
  features: { board: true, ranking: true, rankPeople: true, prizes: true, council: true, tickets: true, shop: true, welfare: true, ...more },
  rights: [],
  council: { rights: ["see", "points", "reset", "prize"], public: true },
  types: [
    { name: "gang", label: "Gang", off: [], tiers: [{ name: "A", off: [] }], ranks: [{ name: "leader", label: "Leader" }] },
    { name: "mc", label: "MC", off: ["prizes"], tiers: [{ name: "A", off: [] }], ranks: [] },
    { name: "family", label: "Family", off: ["ranking"], tiers: [{ name: "A", off: [] }], ranks: [] },
  ],
  ranking: { groups: [{ name: "zone", label: "Zones" }, { name: "story", label: "Stories" }] },
  colors: ["111111", "222222", "333333"],
  deeds: ["points", "points_reset", "month_won", "ticket_back"],
});
const t = Object.fromEntries([...readFileSync(new URL("../../config/config.locale.lua", import.meta.url), "utf8").matchAll(/^\s+(\w+) = "(.*)",$/gm)].map((m) => [m[1], m[2]]));
const dates = L.datesOf("en-GB");
const ids = (list) => list.map((one) => one.id);

test("a type without a ranking has no board, and the citizens are the last", () => {
  assert.deepEqual(L.boardsOf(make(), t), [{ id: "gang", label: "Gang" }, { id: "mc", label: "MC" }, { id: "*", label: "Citizens" }]);
  assert.deepEqual(ids(L.boardsOf(make({ rankPeople: false }), t)), ["gang", "mc"]);
  assert.deepEqual(L.boardsOf(make({ ranking: false }), t), []);
});

test("the page is there while there is a board", () => {
  assert.deepEqual(L.pagesOf(make(), 0), ["mine", "board", "rank", "council"]);
  assert.deepEqual(L.pagesOf(make({ ranking: false }), 0), ["mine", "board", "council"]);
});

test("prizes follow the switch and the type", () => {
  assert.equal(L.hasPrizes(make(), "gang"), true);
  assert.equal(L.hasPrizes(make(), "mc"), false);
  assert.equal(L.hasPrizes(make(), "*"), true);
  assert.equal(L.hasPrizes(make({ prizes: false }), "*"), false);
});

test("the council has the page with one of its rights", () => {
  assert.equal(L.officeTabs(make(), 1).includes("rank"), false);
  for (const mask of [3, 5, 9]) assert.equal(L.officeTabs(make(), mask).includes("rank"), true, String(mask));
  assert.equal(L.officeTabs(make({ ranking: false }), 15).includes("rank"), false);
});

test("what another resource shows is not here", () => {
  const gang = { id: 1, type: "gang", tier: "A", tickets: 5, welfare: true };
  const me = { rank: 2, mask: 0 };
  const tabs = (away) => L.tabsOf(make(), gang, me, away);
  assert.deepEqual(tabs({}), ["members", "shop", "welfare"]);
  assert.deepEqual(tabs({ shop: true }), ["members", "tickets", "welfare"]);
  assert.deepEqual(tabs({ trade: true }), ["members", "shop", "welfare"]);
  assert.deepEqual(tabs({ shop: true, trade: true, welfare: true }), ["members"]);
});

test("points have their sign, a month its name", () => {
  assert.equal(L.signed(1200), "+1,200");
  assert.equal(L.signed("-40"), "-40");
  assert.equal(L.signed(0), "0");
  assert.equal(dates.month(202612), "December 2026");
  assert.equal(dates.month(202701), "January 2027");
  assert.equal(dates.month(undefined), "");
});

test("months go one by one and end at the one that runs", () => {
  const page = { month: 202701, months: [202612, 202610] };
  assert.equal(L.monthBeside(page, 202701, -1), 202612);
  assert.equal(L.monthBeside(page, 202612, -1), 202610);
  assert.equal(L.monthBeside(page, 202610, -1), undefined);
  assert.equal(L.monthBeside(page, 202610, 1), 202612);
  assert.equal(L.monthBeside(page, 202701, 1), undefined);
});

test("the log says who did it to those who may know", () => {
  const holder = { id: 1, name: "Harbour Hawks" };
  const line = (more) => L.rankText(make(), { what: 1, holder, group: "zone", points: 25, who: 0, ...more }, t, dates);
  assert.deepEqual(line({}), { amount: "+25", title: "Harbour Hawks", small: "Zones, Server" });
  assert.equal(line({ who: 1, points: -5 }).small, "Zones, Council");
  assert.equal(line({ who: 1, by: "Navin Sax" }).small, "Zones, Council, Navin Sax");
  assert.equal(line({ who: 2 }).small, "Zones, Admin");
  assert.equal(line({ group: "gone" }).small, "gone, Server");
  assert.deepEqual(line({ what: 2, who: 2, month: 202612, holder: undefined, group: undefined }), { title: "All set back to zero", small: "All points, December 2026, Admin" });
  assert.deepEqual(line({ what: 2, who: 1 }), { title: "Harbour Hawks", small: "Set back to zero, Zones, All time, Council" });
  assert.deepEqual(line({ what: 3, who: 2 }), { title: "Prizes changed", small: "Admin" });
});

test("the history of a gang tells points and months", () => {
  const text = (what, more) => L.deedText(make(), { what, ...more }, t, dates);
  assert.match(text(1, { who: "Late", after: "-1200" }), /-1,200/);
  assert.match(text(3, { before: "202612", after: "2" }), /December 2026/);
  assert.match(text(4, { after: "1500" }), /1,500/);
});

test("a citizen has the first letters of the name as a badge", () => {
  assert.deepEqual(L.faceOf(make(), { id: 4, name: "Ivy de Marlowe" }), { tag: "ID", color: "222222", shape: "disc" });
  assert.equal(L.faceOf(make(), { id: 4, name: "" }).tag, "");
  const gang = { id: 1, name: "Harbour Hawks", shape: "shield" };
  assert.equal(L.faceOf(make(), gang), gang);
});

test("the council sees gangs without points, and does not get a 0 for what it was not told", () => {
  const gangs = [{ id: 1, name: "Ember", type: "gang" }, { id: 2, name: "Dusk", type: "gang" }, { id: 3, name: "Iron", type: "mc" }];
  const month = { rows: [{ id: 1, name: "Ember", points: 5, place: 1 }], count: 1 };
  const rows = L.holdersOf("gang", gangs, month, { rows: [], count: 0 });
  assert.deepEqual(rows.map((row) => [row.id, row.month, row.ever]), [[1, 5, 0], [2, 0, 0]]);
  const cut = L.holdersOf("gang", gangs, { ...month, count: 7 }, { rows: [], count: 0 });
  assert.equal(cut[1].month, null);
  assert.deepEqual(ids(L.holdersOf("*", gangs, month, { rows: [], count: 0 })), [1]);
});

test("goods are ready once every line has a count, and the server gets no texts", () => {
  const goods = (...rows) => L.goodsOf(rows.map((row) => L.goodDraft(row)));
  assert.deepEqual(goods({ kind: 1, name: "bread", label: "Bread", count: 5 }), [{ kind: 1, name: "bread", count: 5 }]);
  assert.equal(L.goodsOf([{ ...L.goodDraft({ kind: 1, name: "bread" }), count: "" }]), null);
  assert.equal(goods(), null);
  assert.deepEqual(goods({ kind: 3, name: "WEAPON_PISTOL", count: 9, ammo: 30 }), [{ kind: 3, name: "WEAPON_PISTOL", count: 1, ammo: 30 }]);
  assert.deepEqual(goods({ kind: 4, name: "dinghy", label: "Dinghy", code: "DINGHY", type: "boat", garage: "harbour" }), [{ kind: 4, name: "dinghy", count: 1, type: "boat", garage: "harbour" }]);
});

const STOCK = [
  { kind: 1, name: "water", label: "Water" },
  { kind: 1, name: "bread", label: "Bread" },
  { kind: 1, name: "bread_old", label: "Bread" },
  { kind: 1, name: "plain" },
  { kind: 2, name: "money", label: "Cash" },
  { kind: 4, name: "sultan", label: "Sultan", type: "car" },
];

test("things are picked by the name players read, two with the same one get a hint", () => {
  const all = L.pickList(STOCK, 1, "", "en-GB");
  assert.deepEqual(all.map((good) => [good.name, good.hint]), [["bread", "bread"], ["bread_old", "bread_old"], ["plain", ""], ["water", ""]]);
  assert.deepEqual(L.pickList(STOCK, 1, "wat", "en-GB").map((good) => good.name), ["water"]);
  assert.deepEqual(L.pickList(STOCK, 1, "bread_o", "en-GB").map((good) => [good.name, good.hint]), [["bread_old", "bread_old"]]);
  assert.deepEqual(L.pickList(STOCK, 2, "bread", "en-GB"), []);
});

test("only kinds there is something of, and the council may give, are offered", () => {
  assert.deepEqual(L.kindsOf(STOCK), [1, 2, 4]);
  assert.deepEqual(L.kindsOf(STOCK, { item: 5, vehicle: 0, weapon: 1 }), [1]);
  assert.deepEqual(L.kindsOf([]), []);
});

test("picking again lets go, and nothing goes over the most", () => {
  const one = L.pickGood([], STOCK[0], 2);
  assert.deepEqual(one, [{ kind: 1, name: "water", label: "Water", count: "1", ammo: "" }]);
  const two = L.pickGood(one, STOCK[4], 2);
  assert.equal(two.length, 2);
  assert.equal(L.pickGood(two, STOCK[1], 2), two);
  assert.deepEqual(L.pickGood(two, STOCK[0], 2).map((row) => row.name), ["money"]);
});

test("of two of the same only one goes", () => {
  const car = { kind: 4, name: "sultan" };
  const two = [L.goodDraft({ ...car, count: 1 }), L.goodDraft({ kind: 1, name: "bread" }), L.goodDraft({ ...car, count: 1 })];
  assert.deepEqual(L.pickGood(two, car, 10).map((row) => row.name), ["sultan", "bread"]);
});

test("all places share what fits together", () => {
  const rows = [9, 10, 3].map((n) => ({ goods: Array(n).fill({}) }));
  assert.equal(L.roomFor(rows, rows[2], { things: 10, together: 60 }), 10);
  assert.equal(L.roomFor(rows, rows[2], { things: 10, together: 22 }), 3);
});

test("numbers are kept without what stands between them", () => {
  assert.equal(L.digitsOf("100,000"), "100000");
  assert.equal(L.digitsOf("007"), "7");
  assert.equal(L.digitsOf("0"), "0");
  assert.equal(L.digitsOf("ab"), "");
  assert.equal(L.digitsOf("12345", 4), "1234");
});

test("a place wins once", () => {
  const row = (from, to) => ({ from, to, goods: [L.goodDraft({ kind: 1, name: "bread" })] });
  const places = (...rows) => L.prizesOf(rows, 100)?.map((one) => [one.from, one.to]);
  assert.deepEqual(places(row("3", "5"), row("1", "")), [[1, 1], [3, 5]]);
  assert.equal(places(row("1", "3"), row("3", "4")), undefined);
  assert.equal(places(row("5", "3")), undefined);
  assert.equal(places(row("0", "3")), undefined);
  assert.equal(places(row("99", "101")), undefined);
  assert.deepEqual(places(), []);
});
