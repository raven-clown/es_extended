import assert from "node:assert/strict";
import { test } from "node:test";
import { NO_LIMIT, locks } from "../src/lib/rooms.js";
import { counts, isHead, names, note, quiet, report, said } from "../src/lib/talk.js";

const TO = { side: 1, council: 2 };
const match = { place: 3, people: { 1: { name: "Ken" }, 3: { name: "Me" } } };

test("a line goes to its own tab, and the closed chat shows the tab it belongs to", () => {
  const chat = quiet();
  said(chat, match, { to: TO.side, place: 1, text: "Left" }, TO, 1);
  assert.deepEqual(chat.side, [{ id: 1, me: false, council: false, name: "Ken", text: "Left" }]);
  said(chat, match, { to: TO.council, place: 0, text: "Coming", name: "Rosa" }, TO, 2);
  assert.equal(chat.tab, "council");
  assert.deepEqual([chat.council[0].name, chat.council[0].council, chat.council[0].me], ["Rosa", true, false]);
  chat.open = true;
  chat.tab = "council";
  said(chat, match, { to: TO.side, place: 1, text: "Right" }, TO, 3);
  assert.equal(chat.tab, "council");
});

test("somebody who left before their line came does not break it, and only the last lines are kept", () => {
  const chat = quiet();
  for (let i = 0; i < 100; i++) said(chat, match, { to: TO.side, place: 99, text: String(i) }, TO, i);
  assert.equal(chat.side.length, 30);
  assert.deepEqual([chat.side[0].text, chat.side[29].text, chat.side[29].name], ["70", "99", ""]);
  note(chat, "Back in the base", 200);
  assert.deepEqual([chat.council.at(-1).note, chat.tab], [true, "council"]);
});

test("without reports the page speaks in the only tab there is", () => {
  const chat = quiet();
  note(chat, "They want a pause", 1, false);
  assert.deepEqual([chat.side.length, chat.council.length, chat.tab], [1, 0, "side"]);
});

test("a new line to the council asks again who reads it, unless somebody has it", () => {
  const chat = quiet();
  chat.reached = 3;
  said(chat, match, { to: TO.council, place: 3, text: "Help" }, TO, 1);
  assert.equal(chat.reached, null);
  chat.reached = 3;
  chat.by = "Rosa";
  said(chat, match, { to: TO.council, place: 3, text: "Still" }, TO, 2);
  assert.equal(chat.reached, 3);
});

test("only the two heads have the buttons, a viewer never does", () => {
  const chat = { ...quiet(), heads: [3, 8] };
  assert.equal(isHead(chat, { place: 3 }), true);
  assert.equal(isHead(chat, { place: 4 }), false);
  assert.equal(isHead({ ...quiet(), heads: [0, 0] }, { place: 0 }), false);
});

test("open reports first, the oldest on top, and a finished one is gone", () => {
  let list = [];
  list = report(list, { id: 1, code: "AAAAA", age: 1000 }, 5000);
  list = report(list, { id: 2, code: "AAAAA", age: 4000 }, 5000);
  assert.deepEqual(list.map((one) => one.id), [2, 1]);
  list = report(list, { id: 2, code: "AAAAA", age: 4500, by: "Rosa" }, 5500);
  assert.deepEqual(list.map((one) => one.id), [1, 2]);
  assert.deepEqual(counts(list), [1, 1]);
  list = report(list, { id: 1 }, 6000);
  assert.deepEqual(counts(list), [0, 1]);
});

test("the flat list of names, also when a part of it is missing", () => {
  assert.deepEqual(names([3, 500, 250, 820, 4, 1]), [{ place: 3, x: 50, y: 25, size: 0.82 }]);
  assert.deepEqual(names([]), []);
});

test("limits show each weapon once, and guns only where guns are allowed", () => {
  const list = [
    { name: "BAT", main: 1, kind: 1, most: 3 }, { name: "BAT_GOLD", main: 1, kind: 1, most: 3 }, { name: "PISTOL", main: 3, kind: 2, most: NO_LIMIT }, { name: "SECRET", main: 4, kind: 1, hidden: true, most: 1 },
  ];
  assert.deepEqual(locks(list, 1).map((row) => row.code), [1]);
  assert.deepEqual(locks(list, 2).map((row) => row.code), [1, 3]);
});
