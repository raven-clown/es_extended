import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as L from "../src/lib/logic.js";

const DAY = 86400;
const RIGHTS = [["invite", "invite"], ["kick", "kick"], ["rank", "promote"], ["reserve", "reserve"], ["seen", "seen"], ["notice", "notice"], ["edit"], ["history", "history"]];
const NAMES = "board council create disband invite kick leave promote ranks reserve wait notice history profile seen protect marks".split(" ");
const COUNCIL = ["see", "create", "edit", "disband", "restore", "add", "kick", "rank", "wait", "protect", "log"];
const ALL = 2 ** RIGHTS.length - 1;

// The config as the server sends it. What is off has no right in it
function make(off = [], more = {}) {
  const features = Object.fromEntries(NAMES.map((name) => [name, !off.includes(name)]));
  return {
    features,
    rights: RIGHTS.map(([name, feature], bit) => ({ name, bit, feature, group: bit < 5 ? "people" : "gang" })).filter((r) => !r.feature || features[r.feature]),
    types: [
      {
        name: "gang",
        label: "Gang",
        off: [],
        tiers: [{ name: "A", members: 20, reserve: 4, off: [] }, { name: "F", members: 10, reserve: 0, off: ["history"] }],
        ranks: [
          { name: "leader", label: "Leader", rights: RIGHTS.map((r) => r[0]) },
          { name: "deputy", label: "Deputy", rights: ["invite", "kick", "rank", "reserve"] },
          { name: "member", label: "Member", rights: ["invite"] },
        ],
        reserve: ["seen"],
      },
      { name: "family", label: "Family", off: ["ranks"], tiers: [{ name: "Gold", members: 9, reserve: 0, off: [] }], ranks: [], reserve: [] },
    ],
    marks: [{ name: "blacklist", label: "Blacklist" }],
    council: { rights: COUNCIL, public: true },
    deeds: ["created", "marks", "most", "kicked", "protected"],
    whys: ["left"],
    ...more,
  };
}

const gang = { id: 1, type: "gang", tier: "A", main: 3, spare: 1, most: 20, spares: 4 };
const leader = { n: 1, rank: 1, mask: ALL };
const deputy = { n: 2, rank: 2, mask: 0b1111 };
const member = { n: 3, rank: 3 };
const spare = { n: 4, rank: 3, reserve: true };
const ids = (list) => list.map((a) => (a.up === undefined ? a.id : `${a.id}${a.up ? "+" : "-"}`));

test("pages, tabs and buttons go away with their switch", () => {
  assert.deepEqual(L.pagesOf(make(), 1), ["mine", "board", "council"]);
  assert.deepEqual(L.pagesOf(make(["board"]), 1), ["mine", "council"]);
  assert.deepEqual(L.pagesOf(make(["council"]), 1), ["mine", "board"]);
  assert.deepEqual(L.pagesOf(make([], { council: { rights: COUNCIL, public: false } }), 0), ["mine", "board"]);

  assert.deepEqual(L.tabsOf(make(), gang, leader), ["members", "history", "ranks"]);
  assert.deepEqual(L.tabsOf(make(["history"]), gang, leader), ["members", "ranks"]);
  assert.deepEqual(L.tabsOf(make(["ranks", "history"]), gang, leader), ["members"]);

  assert.deepEqual(ids(L.memberActions(make(), gang, leader, { ...member })), ["rank+", "reserve", "lead", "kick"]);
  assert.deepEqual(ids(L.memberActions(make(["promote"]), gang, leader, member)), ["reserve", "kick"]);
  assert.deepEqual(ids(L.memberActions(make(["reserve"]), gang, leader, member)), ["rank+", "lead", "kick"]);
  assert.deepEqual(ids(L.memberActions(make(["kick"]), gang, leader, member)), ["rank+", "reserve", "lead"]);
  assert.deepEqual(L.memberActions(make(["kick", "promote", "reserve"]), gang, leader, member), []);

  assert.deepEqual(L.officeTabs(make(), 2047), ["gangs", "waits", "staff", "log"]);
  assert.deepEqual(L.officeTabs(make(["wait"]), 2047), ["gangs", "staff", "log"]);
});

test("a type and a tier turn off more, never on", () => {
  const config = make();
  assert.equal(L.on(config, "history", gang), true);
  assert.equal(L.on(config, "history", { type: "gang", tier: "F" }), false);
  assert.equal(L.on(config, "ranks", { type: "family", tier: "Gold" }), false);
  assert.equal(L.on(make(["ranks"]), "ranks", gang), false);
  assert.equal(L.on(config, "history", { type: "gang", tier: "gone" }), false);
});

test("nobody has a button for somebody as high as they are", () => {
  const config = make();
  assert.deepEqual(L.memberActions(config, gang, deputy, leader), []);
  assert.deepEqual(L.memberActions(config, gang, deputy, { n: 5, rank: 2 }), []);
  assert.deepEqual(L.memberActions(config, gang, deputy, deputy), []);
  assert.deepEqual(ids(L.memberActions(config, gang, deputy, member)), ["reserve", "kick"]);
  assert.deepEqual(ids(L.memberActions(config, gang, leader, { n: 5, rank: 2 })), ["rank-", "reserve", "lead", "kick"]);
  assert.deepEqual(ids(L.memberActions(config, gang, { n: 3, rank: 3, mask: 1 }, spare)), []);
});

test("a full gang keeps its reserves", () => {
  const full = { ...gang, main: 20, spare: 4 };
  const back = L.memberActions(make(), full, leader, spare);
  assert.deepEqual(back.map((a) => [a.id, !!a.full]), [["reserve", true], ["lead", true], ["kick", false]]);
  assert.equal(L.memberActions(make(), full, leader, member).find((a) => a.id === "reserve").full, true);
  assert.equal(L.memberActions(make(), { ...gang, spares: 0 }, leader, member).some((a) => a.id === "reserve"), false);
});

test("the council does only what its grade can", () => {
  const config = make();
  assert.deepEqual(L.officeTabs(config, 0), ["staff"]);
  assert.deepEqual(L.officeTabs(config, 1), ["gangs", "waits", "staff"]);
  assert.deepEqual(L.officeActions(config, 1, gang, member), []);
  assert.deepEqual(ids(L.officeActions(config, 1 + 64, gang, member)), ["kick"]);
  assert.deepEqual(ids(L.officeActions(config, 2047, gang, member)), ["rank+", "reserve", "lead", "kick"]);
  assert.deepEqual(L.officeActions(config, 2047, gang, { n: 1, rank: 1 }), []);
});

test("rights past the 31st still work", () => {
  const config = { rights: [{ name: "far", bit: 40 }, { name: "near", bit: 2 }] };
  assert.equal(L.has(config, 2 ** 40, "far"), true);
  assert.equal(L.has(config, 2 ** 40, "near"), false);
  assert.equal(L.has(config, 2 ** 40, "unknown"), false);
  assert.equal(L.office(make(), 2047, "unknown"), false);
});

test("the list has the highest rank first and reserves last", () => {
  const t = { reserves: "Reserves" };
  const named = { ...gang, ranks: { deputy: { label: "Second", rights: [] } } };
  const rows = [{ ...spare, joined: 5 }, { ...member, joined: 9 }, { n: 7, rank: 3, joined: 2 }, { ...deputy, joined: 1 }, { ...leader, joined: 1 }];
  assert.deepEqual(L.groupsOf(make(), named, rows, t).map((g) => [g.label, g.rows.map((m) => m.n)]), [["Leader", [1]], ["Second", [2]], ["Member", [7, 3]], ["Reserves", [4]]]);
});

test("away counts only who is not here and was here once", () => {
  const now = 100 * DAY;
  const list = [{ on: true, seen: 0 }, { seen: now - 8 * DAY }, { seen: now - 15 * DAY }, { seen: 0 }, {}];
  assert.deepEqual(L.awaySteps(list, now), [7, 14]);
  assert.equal(list.filter((m) => L.isAway(m, 7, now)).length, 2);
});

test("days are counted by the calendar", () => {
  const t = { online: "on", today: "today", yesterday: "yesterday", days_ago: "{days} ago", never_seen: "never" };
  const at = (d, h) => new Date(2026, 11, d, h).getTime() / 1000;
  assert.equal(L.seenText({ seen: at(23, 23) }, at(24, 1), t), "yesterday");
  assert.equal(L.seenText({ seen: at(24, 0) }, at(24, 23), t), "today");
  assert.equal(L.seenText({ seen: at(20, 12) }, at(24, 1), t), "4 ago");
  assert.equal(L.seenText({ seen: 0 }, at(24, 1), t), "never");
  assert.equal(L.seenText({}, at(24, 1), t), "");
});

test("a change is put into the open gang, one of another gang is not", () => {
  const view = { gang, me: leader, members: [leader, deputy, member] };
  const next = L.applyChange(view, { id: 1, gone: [2], rows: [{ n: 3, rank: 2 }, { n: 9, rank: 3 }], head: { ...gang, name: "New" } });
  assert.deepEqual(next.members.map((m) => [m.n, m.rank]), [[1, 1], [3, 2], [9, 3]]);
  assert.equal(next.gang.name, "New");
  assert.equal(next.me, leader);
  assert.equal(L.applyChange(view, { id: 2, over: true }), view);
  assert.equal(L.applyChange(view, { id: 1, over: true }), null);
  assert.equal(view.members.length, 3);
});

test("the board takes only what is newer", () => {
  let board = L.applyBoard(null, { epoch: 1, rev: 4, whole: true, rows: [{ id: 1, name: "A" }, { id: 2, name: "B" }] });
  board = L.applyBoard(board, { epoch: 1, rev: 6, rows: [{ id: 2, name: "C" }], gone: [1] });
  assert.deepEqual([...board.rows.values()], [{ id: 2, name: "C" }]);
  assert.equal(board.rev, 6);
  assert.equal(L.applyBoard(board, { epoch: 2, rev: 1, whole: true, rows: [] }).rows.size, 0);
});

test("a change that came before the board is not lost, an older one changes nothing", () => {
  const board = L.applyBoard(null, { epoch: 1, rev: 5, whole: true, rows: [{ id: 1, name: "A" }, { id: 2, name: "B" }] });
  assert.equal(L.boardChange(board, { id: 1, rev: 4 }), board);
  const next = L.boardChange(L.boardChange(board, { id: 1, rev: 6 }), { id: 3, gang: { id: 3, name: "C" }, rev: 7 });
  assert.deepEqual([[...next.rows.keys()], next.rev], [[2, 3], 7]);
});

test("changing one right keeps the others, also one the page does not know", () => {
  assert.deepEqual(L.withRight(["invite", "shop"], "kick", true), ["invite", "shop", "kick"]);
  assert.deepEqual(L.withRight(["invite", "shop"], "invite", false), ["shop"]);
  const draft = (rights) => [{ name: "deputy", label: "Deputy", rights }];
  assert.equal(L.sameDraft(draft(["a", "b"]), draft(["b", "a"])), true);
  assert.equal(L.sameDraft(draft(["a"]), draft(["b"])), false);
});

test("a right goes with the feature its own one belongs to", () => {
  const config = make([], { rights: [{ name: "bank_bill", bit: 0, group: "bank", feature: "bankBills", whole: "bank" }] });
  Object.assign(config.features, { bank: true, bankBills: true });
  assert.equal(L.rankRows(config, gang).length, 1);
  config.types[0].off = ["bank"];
  assert.equal(L.rankRows(config, gang).length, 0);
  config.types[0].off = ["bankBills"];
  assert.equal(L.rankRows(config, gang).length, 0);
});

test("a right that left the page is nothing to save", () => {
  const draft = (rights, label = "Deputy") => [{ name: "deputy", label, rights }];
  const shown = ["invite", "kick"];
  assert.equal(L.sameDraft(draft(["invite", "bank_out"]), draft(["invite"]), shown), true);
  assert.equal(L.sameDraft(draft(["kick", "bank_out"]), draft(["invite"]), shown), false);
  assert.equal(L.sameDraft(draft(["invite"], "Second"), draft(["invite"]), shown), false);
});

test("the board is sorted by tier, then by name, and can be searched", () => {
  const rows = [{ id: 1, type: "gang", tier: "F", name: "Zed", tag: "ZZ" }, { id: 2, type: "gang", tier: "A", name: "Bay", tag: "BAY" }, { id: 3, type: "gang", tier: "A", name: "Ace High", tag: "ACE" }, { id: 4, type: "family", tier: "Gold", name: "Kin", tag: "KIN" }];
  assert.deepEqual(L.boardOf(make(), rows, "gang", "").map((g) => [g.tier, g.rows.map((r) => r.id)]), [["A", [3, 2]], ["F", [1]]]);
  assert.deepEqual(L.boardOf(make(), rows, "gang", "acehigh").map((g) => g.rows[0].id), [3]);
  assert.deepEqual(L.boardOf(make(), rows, "gang", "zz").map((g) => g.rows[0].id), [1]);
});

test("the history reads well when something is empty", () => {
  const t = { deed_marks: "Mark set: {after}", deed_marks_none: "Marks removed", deed_most: "Room for {after}", deed_most_none: "As in the tier", deed_kicked: "{who} was taken out", by_council: "Council, {name}", by_script: "Server" };
  const dates = L.datesOf("en-GB");
  const say = (row) => L.deedText(make(), row, t, dates);
  assert.equal(say({ what: 2, after: "blacklist, old" }), "Mark set: Blacklist, old");
  assert.equal(say({ what: 2 }), "Marks removed");
  assert.equal(say({ what: 3, after: "30" }), "Room for 30");
  assert.equal(say({ what: 3 }), "As in the tier");
  assert.equal(L.deedNote(make(), { what: 4, after: "Why" }), "Why");
  assert.equal(L.deedNote(make(), { what: 3, after: "30" }), "");
  assert.deepEqual([L.byText({ by: "Ann", council: true }, t), L.byText({ by: "Ann" }, t), L.byText({}, t)], ["Council, Ann", "Ann", "Server"]);
});

test("only what changed is sent, and only the council sends its own fields", () => {
  const before = { name: "A", tag: "AA", color: "1", shape: "hex", logo: "", tier: "A", most: false, marks: ["x", "y"] };
  assert.deepEqual(L.changesOf(before, { ...before, marks: ["y", "x"] }, true), {});
  assert.deepEqual(L.changesOf(before, { ...before, name: " A ", tag: "BB", tier: "F" }, false), { tag: "BB" });
  assert.deepEqual(L.changesOf({ ...before, most: 30 }, { ...before, tier: "F", marks: [] }, true), { tier: "F", most: false, marks: [] });
});

test("a form that is open follows the gang", () => {
  const now = { name: "New", tag: "AA", color: "1", shape: "hex" };
  const can = { name: { price: 5 }, tag: {}, logo: {}, color: {} };
  const typed = { name: "Mine", tag: "BB", shape: "round", logo: "", tier: "F" };
  assert.deepEqual(L.openOf(typed, now, can, () => false), { name: "Mine", tag: "BB", tier: "F" });
  assert.deepEqual(L.openOf(typed, now, can, (name) => name === "name"), { tag: "BB", tier: "F" });
  assert.deepEqual(L.openOf({ ...typed, name: "New" }, now, can, () => false), { tag: "BB", tier: "F" });
});

// The form with fields of its own, and the council with a right for each
function form(fields, off = []) {
  const rights = [...COUNCIL, "edit_name", "edit_tag", "edit_color", "edit_shape", "edit_logo"];
  const config = make(off, { logos: ["wolf.png"], shapes: ["hex", "disc"], council: { rights, public: true } });
  config.features.logo = !off.includes("logo");
  for (const tier of config.types[0].tiers) tier.fields = { name: { by: "council" }, tag: { by: "council" }, color: { by: "council" }, shape: { by: "gang" }, logo: { by: "gang" }, ...fields };
  return config;
}
const rightsOf = (config, ...names) => names.reduce((sum, name) => sum + 2 ** config.council.rights.indexOf(name), 0);

test("the form has only the fields somebody can change", () => {
  const paid = { by: "gang", price: 500, from: "gang", days: 3, ask: true };
  assert.deepEqual(L.fieldsOf(form(), gang), { shape: {}, logo: {} });
  assert.deepEqual(L.fieldsOf(form({ name: paid }), gang).name, { price: 500, from: "gang", days: 3, ask: true });
  assert.deepEqual(Object.keys(L.fieldsOf(form({}, ["logo"]), gang)), ["shape"]);
  assert.equal(L.canEdit(form({ shape: { by: "council" } }, ["logo"]), gang), false);
  assert.equal(L.canEdit(form(), gang), true);
});

test("the council has every field with edit, or the single ones of its rights, and none of them costs anything", () => {
  const config = form({ name: { by: "gang", price: 500, days: 3, ask: true }, color: { by: "nobody" } });
  assert.deepEqual(L.fieldsOf(config, gang, { council: rightsOf(config, "edit") }), { name: {}, tag: {}, shape: {}, logo: {} });
  assert.deepEqual(L.fieldsOf(config, gang, { council: rightsOf(config, "edit_color", "edit_logo") }), { logo: {} });
  assert.equal(L.canEdit(config, gang, rightsOf(config, "see", "kick")), false);
  const locked = form(Object.fromEntries(L.FIELDS.map((name) => [name, { by: "nobody" }])));
  assert.deepEqual([L.canEdit(locked, gang, rightsOf(locked, "edit")), L.canEdit(locked, gang, rightsOf(locked, "edit_name")), L.canEdit(locked, gang)], [true, false, false]);
});

test("a gang is founded with its name and tag and what is free at once", () => {
  const config = form({ name: { by: "nobody" }, shape: { by: "gang", price: 5 }, color: { by: "gang", days: 3 } });
  assert.deepEqual(Object.keys(L.fieldsOf(config, gang, { founding: true })), ["name", "tag", "color", "logo"]);
});

test("the button has the whole price and says when all of it waits", () => {
  const fields = { name: { price: 500, ask: true }, shape: { price: 7 }, logo: { price: 20, ask: true } };
  assert.deepEqual(L.costOf(fields, { name: "A", shape: "hex" }), { price: 507, ask: false });
  assert.deepEqual(L.costOf(fields, { name: "A", logo: "x" }), { price: 520, ask: true });
  assert.deepEqual(L.costOf(fields, { logo: "" }), { price: 0, ask: false });
  assert.deepEqual(L.costOf(fields, {}), { price: 0, ask: false });
});

test("the history says what was asked for", () => {
  const t = { deed_field_ask: "Sent: {what}", deed_field_yes: "Allowed for {who}: {what}", field_name: "Name", field_color: "Colour" };
  const config = make([], { deeds: ["field_ask", "field_yes"] });
  const say = (row) => L.deedText(config, row, t, L.datesOf("en-GB"));
  assert.equal(say({ what: 1, before: "name", after: "Night Hawks" }), "Sent: Name, Night Hawks");
  assert.equal(say({ what: 2, who: "Ann", before: "color" }), "Allowed for Ann: Colour");
});

test("the leader keeps every right in the draft of the ranks", () => {
  const own = { ...gang, ranks: { leader: { label: "Boss", rights: [] }, deputy: { label: "Second", rights: ["kick"] } } };
  const draft = L.rankDraft(make(), own);
  assert.deepEqual(draft.map((r) => [r.name, r.label, r.rights.length]), [["leader", "Boss", 8], ["deputy", "Second", 1], ["member", "Member", 1], ["reserve", null, 1]]);
  assert.equal(L.rankDraft(make(["reserve"]), gang).length, 3);
  assert.deepEqual(L.rankRows(make(["history", "notice"]), gang).map((g) => g.rights.length), [5, 1]);
  assert.deepEqual(L.draftOf(draft).reserve, { label: undefined, rights: ["seen"] });
});

test("letters on the accent can be read", () => {
  assert.equal(L.onAccent("#0aaffb"), "#ffffff");
  assert.equal(L.onAccent("#e6e9f0"), "#10131b");
  assert.equal(L.toneOf("ce702e"), "206, 112, 46");
  assert.equal(L.toneOf("nonsense"), "138, 146, 160");
});

test("any colour can be behind white letters, the ready made ones stay as they are", () => {
  for (const color of ["ce702e", "d8a52c", "5ca854", "2c968c", "3f78c8", "7a62ce", "c25594", "8a92a0", "c4443c", "4a4f5c"]) assert.equal(L.toneOf(color), L.rgbOf(color));
  assert.equal(L.rgbOf("#FFFFFF"), "255, 255, 255");
  const sum = (color) => L.toneOf(color).split(", ").reduce((all, v) => all + Number(v), 0);
  assert.ok(sum("ffffff") < 600 && sum("ffff00") < 510 && sum("000000") > 120 && sum("0a0014") > 60);
});

test("a colour comes back from its code, its parts and the picker", () => {
  assert.deepEqual(["#3F78C8", " 3f78c8 ", "38c", "#12345", "1234567", "red", ""].map(L.codeOf), ["3f78c8", "3f78c8", "3388cc", null, null, null, null]);
  for (const color of ["000000", "ffffff", "ff0000", "00ff00", "0000ff", "3f78c8", "ce702e", "808080", "010203", "fefdfc", "c25594"]) assert.equal(L.hexFrom(L.hsvOf(color)), color);
  assert.deepEqual(L.hsvOf("0000ff"), { h: 240, s: 1, v: 1 });
  assert.equal(L.withPart("3f78c8", 0, "255"), "ff78c8");
  assert.deepEqual([L.withPart("3f78c8", 1, 999), L.withPart("3f78c8", 2, ""), L.withPart("3f78c8", 2, "x"), L.partOf("3f78c8", 1)], ["3fffc8", "3f7800", "3f7800", 120]);
});

test("texts are filled in once and stay text", () => {
  assert.equal(L.fill("{name} {none}", { name: "{days}" }), "{days} ");
  assert.equal(L.waitText(0, { kick_text: "after {days}", kick_text_now: "now {name}" }, "kick", { name: "Ann" }), "now Ann");
});

// Stories
const T = {
  date_locale: "en-GB", story_draw: "Draw", story_winner: "{gang} won", state_waiting: "Not started", state_running: "Running", state_paused: "Paused", state_cancelled: "Cancelled",
  story_starts: "Starts {date}", story_ends: "Ends {date}", story_ended_on: "Over since {date}", story_empty: "nothing", story_field_need: "Points to win", story_field_stake: "Stake", story_field_place: "Place",
  deed_story_edit: "{who}, {what}: {before} to {after}", banner_start: "Started", banner_score: "New points",
};
const RULES = { features: { stake: true }, story: { least: 3 } };
const tale = (more = {}) => ({ id: 1, a: { id: 10, name: "Hawks" }, b: { id: 20, name: "Exiles" }, state: 2, sa: 0, sb: 0, name: "Debts", fights: 9, need: 5, from: 1000, till: 9000, ...more });
const does = (story, now = 2000) => L.storyActions(story, now).map((a) => a.id);

test("the page of stories is there with its switch only", () => {
  const config = make();
  config.features.story = true;
  assert.deepEqual(L.pagesOf(config, 0), ["mine", "board", "story", "council"]);
});

test("a win rate needs enough results, draws do not count", () => {
  assert.equal(L.rateOf(RULES, undefined), null);
  assert.equal(L.rateOf(RULES, { won: 2, lost: 0, draw: 5 }), null);
  assert.equal(L.rateOf(RULES, { won: 2, lost: 1, draw: 5 }), 67);
  assert.equal(L.rateOf({ story: { least: 0 } }, { won: 0, lost: 0, draw: 1 }), null);
  assert.equal(L.rateOf(RULES, { won: 0, lost: 3, draw: 0 }), 0);
});

test("the board goes by win rate inside a tier, without one at the end", () => {
  const config = { ...make(), story: { least: 1 } };
  const row = (id, name, tier, won, lost) => ({ id, name, tag: name, type: "gang", tier, record: won === undefined ? undefined : { won, lost, draw: 0 } });
  const rows = [row(1, "A", "A"), row(2, "B", "A", 0, 2), row(3, "C", "A", 1, 1), row(4, "D", "A", 3, 3), row(5, "E", "F", 9, 0)];
  const order = (sort) => L.boardOf(config, rows, "gang", "", sort).map((t) => t.rows.map((g) => g.name).join(""));
  assert.deepEqual(order("rate"), ["DCBA", "E"]);
  assert.deepEqual(order("name"), ["ABCD", "E"]);
});

test("how a story ended, seen from both sides", () => {
  const over = tale({ state: 4, sa: 5, sb: 2, at: 5000 });
  assert.deepEqual([L.resultOf(over, 10), L.resultOf(over, 20), L.storyEnd(over, T)], ["won", "lost", "Hawks won"]);
  assert.deepEqual([L.resultOf(tale({ state: 4, sa: 2, sb: 2 }), 10), L.storyEnd(tale({ state: 4 }), T)], ["draw", "Draw"]);
  assert.deepEqual([L.resultOf(tale({ state: 5, sa: 4 }), 10), L.resultOf(tale(), 10)], ["cancelled", null]);
  assert.deepEqual([L.bannerText({ story: over, what: "end" }, T), L.bannerText({ story: over, what: "score" }, T)], ["Hawks won", "New points"]);
});

test("the council sees only what works with a story", () => {
  assert.deepEqual(does(tale({ state: 1 })), ["start", "edit", "cancel"]);
  assert.deepEqual(does(tale()), ["pause", "finish", "edit", "cancel"]);
  assert.deepEqual(does(tale({ state: 3 })), ["start", "finish", "edit", "cancel"]);
  assert.deepEqual(does(tale({ state: 4, sa: 2 })), ["start"]);
  assert.deepEqual([does(tale({ state: 4, sa: 5 })), does(tale({ state: 4 }), 9000), does(tale({ state: 5 }))], [[], [], []]);
});

test("a contract sends all of a new story and only the changes of an old one", () => {
  const form = { name: " Debts ", fights: "9", need: "5", count: "", place: "", stake: "0", from: 1000, till: 9000, now: false };
  assert.deepEqual(L.contractOf(RULES, { ...form, now: true }), { name: "Debts", fights: 9, need: 5, count: "", place: "", stake: 0, from: false, till: 9000 });
  assert.deepEqual(L.contractOf(RULES, form, tale()), {});
  assert.deepEqual(L.contractOf(RULES, { ...form, need: "0", place: "Pier" }, tale()), { need: 0, place: "Pier" });
  assert.equal("stake" in L.contractOf({ features: {} }, form), false);
  for (const wrong of [{ name: "x" }, { fights: "" }, { fights: "0" }, { till: 1000 }]) assert.equal(L.contractOf(RULES, { ...form, ...wrong }), null);
});

test("a time is typed with or without the colon", () => {
  const day = Math.floor(new Date(2026, 11, 24, 10, 5).getTime() / 1000);
  assert.equal(L.clockOf(day), "10:05");
  assert.deepEqual(["20:30", "2030", "8.05", " 0:00 "].map((x) => L.clockOf(L.atTime(day, x))), ["20:30", "20:30", "08:05", "00:00"]);
  assert.deepEqual(["24:00", "12:60", "x", "", "7"].map((x) => L.atTime(day, x)), [null, null, null, null, null]);
  assert.equal(new Date(L.moveDay(day, 8) * 1000).getDate(), 1);
  assert.equal(L.clockOf(L.moveDay(day, 200)), "10:05");
});

test("a change of a contract is shown with its name and value", () => {
  const dates = L.datesOf("en-GB");
  const say = (before, after) => L.deedText({ ...make(), deeds: ["story_edit"] }, { what: 1, who: "Exiles", before, after }, T, dates);
  assert.equal(say("need:5", "need:7"), "Exiles, Points to win: 5 to 7");
  assert.equal(say("stake:0", "stake:25000"), "Exiles, Stake: $0 to $25,000");
  assert.equal(say("place:", "place:Pier: north"), "Exiles, Place: nothing to Pier: north");
});

test("a story that is over leaves the open ones", () => {
  const open = L.storyMap(new Map(), tale());
  assert.equal(L.storyMap(open, tale({ sa: 3 })).get(1).sa, 3);
  assert.equal(L.storyMap(open, tale({ state: 4 })).size, 0);
  assert.equal(open.size, 1);
  const list = [tale({ id: 1, till: 9 }), tale({ id: 2, till: 5, state: 3 }), tale({ id: 3, state: 1 })];
  assert.deepEqual([L.storiesOf(list, "running").map((s) => s.id), L.storiesOf(list, "waiting").map((s) => s.id)], [[2, 1], [3]]);
});

test("the letters on a lit button are the color of the gang, lighter", () => {
  assert.equal(L.litOf("0aaffb"), "rgb(147, 220, 253)");
  assert.equal(L.litOf("000000"), "rgb(143, 143, 143)");
});

test("what stands on the accent wears the color that is readable there", () => {
  const css = readFileSync(new URL("../src/styles/gang.css", import.meta.url), "utf8");
  assert.match(css, /\.r-disc,\n\.r-knob \{\n  color: var\(--on-accent\);/);
  assert.equal(L.onAccent("#ffe600"), "#10131b");
});
