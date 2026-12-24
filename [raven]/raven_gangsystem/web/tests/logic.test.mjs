import { test } from "node:test";
import assert from "node:assert/strict";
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

test("texts are filled in once and stay text", () => {
  assert.equal(L.fill("{name} {none}", { name: "{days}" }), "{days} ");
  assert.equal(L.waitText(0, { kick_text: "after {days}", kick_text_now: "now {name}" }, "kick", { name: "Ann" }), "now Ann");
});
