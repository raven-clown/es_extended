import assert from "node:assert/strict";
import { test } from "node:test";
import { clean, read, shiftBy } from "../src/window/frequency.js";
import { fromLink, square } from "../src/window/picture.js";
import { closes, create, handle, initial, people, rows, sorted, toggle } from "../src/window/state.js";

const room = (channel, text, more) => ({ channel, text, count: 1, password: false, job: false, ...more });
const opened = () => {
  const state = create();
  handle(state, { action: "window", id: 7, channel: 0, text: "0", clicks: true });
  handle(state, { action: "rooms", rooms: [room(1000100, "1"), room(1000250, "2.50", { label: "Police" })], fixed: [{ channel: 1, text: "1", count: 0 }] });
  return state;
};

test("a frequency keeps its digits and one point", () => {
  assert.equal(clean("67,678"), "67.67");
  assert.equal(clean("a1b.2.3"), "1.23");
  assert.equal(clean("007"), "7");
  assert.equal(clean("0.5"), "0.5");
  assert.equal(clean(".5"), "0.5");
  assert.equal(clean("12.5", 0), "12");
  assert.equal(clean(undefined), "");
});

test("the key of the radio closes the window, but not in the middle of a word", () => {
  const field = { tagName: "INPUT" };
  const button = { tagName: "BUTTON" };
  assert.equal(closes({ key: "F3", target: field }, "F3"), true);
  assert.equal(closes({ key: "k", target: button }, "K"), true);
  assert.equal(closes({ key: "k", target: field }, "K"), false);
  assert.equal(closes({ key: "k", target: null }, "K"), true);
  assert.equal(closes({ key: "x", target: button }, "K"), false);
  assert.equal(closes({ key: "x", target: button }, null), false);
});

test("only a frequency within the range counts", () => {
  assert.equal(read("999.99", "1", "999.99"), 999.99);
  assert.equal(read("5.", "1", "999.99"), 5);
  assert.equal(read("1000", "1", "999.99"), null);
  assert.equal(read("0.5", "1", "999.99"), null);
  assert.equal(read("", "1", "999.99"), null);
  assert.equal(shiftBy(1, 900), 12);
  assert.equal(shiftBy(null, 900), 0);
});

test("a room keeps its row when it moves, and one that takes its old place gets a new row", () => {
  const state = opened();
  const { key } = state.rooms[0];
  toggle(state, 1000100);
  handle(state, { action: "moved", from: 1000100, to: 1000300, text: "3" });
  handle(state, { action: "some", rooms: [room(1000300, "3"), room(1000100, "1")], counts: [], gone: [1000100] });
  assert.equal(state.at, 1000300);
  assert.equal(state.rooms.find((one) => one.channel === 1000300).key, key);
  assert.equal(new Set(state.rooms.map((one) => one.key)).size, state.rooms.length);
});

test("counts reach rooms and fixed channels, a room without a job loses its label", () => {
  const state = opened();
  handle(state, { action: "some", rooms: [room(1000250, "2.50")], counts: [{ channel: 1, count: 9 }, { channel: 1000100, count: 4 }, { channel: 5, count: 1 }], gone: [] });
  assert.equal(state.fixed[0].count, 9);
  assert.equal(state.rooms.find((one) => one.channel === 1000100).count, 4);
  assert.equal(state.rooms.find((one) => one.channel === 1000250).label, undefined);
});

test("people of a room that is folded again are left out", () => {
  const state = opened();
  handle(state, { action: "people", channel: 1000100, people: [{ id: 1, name: "A" }] });
  assert.equal(state.people, null);
  assert.equal(toggle(state, 1000100), 1000100);
  assert.equal(rows(state, 30), 8);
  handle(state, { action: "person", channel: 1000100, people: [{ id: 1, name: "A" }], gone: [] });
  assert.equal(state.people, null);
  handle(state, { action: "people", channel: 1000100, people: [{ id: 1, name: "A" }, { id: 2, name: "B" }], talking: [2] });
  handle(state, { action: "person", channel: 1000100, people: [{ id: 2, name: "B", muted: true }], gone: [1] });
  assert.deepEqual(state.people, [{ id: 2, name: "B", muted: true }]);
  assert.deepEqual(state.talking, [2]);
  assert.equal(toggle(state, 1000100), 0);
  assert.equal(state.people, null);
});

test("the search finds a frequency and a job, the own room comes first", () => {
  const { rooms } = opened();
  assert.deepEqual(sorted(rooms, [1000250], "").map((one) => one.channel), [1000250, 1000100]);
  assert.deepEqual(sorted(rooms, [], "2,5").map((one) => one.channel), [1000250]);
  assert.deepEqual(sorted(rooms, [], "POL").map((one) => one.channel), [1000250]);
  assert.deepEqual(sorted(rooms, [], "zz"), []);
});

test("the player stands first, then the names", () => {
  const list = [{ id: 1, name: "Bo" }, { id: 2, name: "Al" }, { id: 7, name: "Zed" }];
  assert.deepEqual(people(list, 7).map((one) => one.id), [7, 2, 1]);
});

test("a name gives its letter, a Thai one with the vowel in front of it", () => {
  assert.equal(initial("nora"), "N");
  assert.equal(initial("เล็ก"), "เล");
  assert.equal(initial("[x] Bo"), "X");
  assert.equal(initial("  "), "?");
});

test("the middle of a picture is kept", () => {
  assert.deepEqual(square(300, 100), { x: 100, y: 0, side: 100 });
  assert.deepEqual(square(100, 300), { x: 0, y: 100, side: 100 });
});

test("a refused link is given back as it came", async () => {
  const why = { why: "No pictures from this site", code: "link_host" };
  assert.deepEqual(await fromLink(" https://a.b/c.png ", {}, async (action, data) => {
    assert.deepEqual([action, data.url], ["link", "https://a.b/c.png"]);
    return why;
  }), why);
});
