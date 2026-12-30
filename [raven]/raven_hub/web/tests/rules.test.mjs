import assert from "node:assert/strict";
import { test } from "node:test";
import { cardsOf, chooser, clockOf, dateOf, discsOf, hms, letters, litOf, orderOf, ordered, pagesOf, pictureOf, rest, roundsOf, timeOf, waitOf } from "../src/lib/rules.js";

const DAY = 86400;
const at = (day, hour, minute = 0) => day * DAY + hour * 3600 + minute * 60;
const race = { id: "event:1", label: "Race", times: [540, 1080, 1200], before: 10, lasts: 30 };

test("times read the same everywhere", () => {
  assert.deepEqual([hms(3661), hms(-5), hms(360000)], ["01:01:01", "00:00:00", "100:00:00"]);
  assert.deepEqual([rest(3608), rest(599), rest(-1)], ["1:00:08", "9:59", "0:00"]);
  assert.deepEqual([timeOf(1080), timeOf(5), timeOf(1440)], ["18:00", "00:05", "00:00"]);
});

test("the clock of the week starts again after Sunday", () => {
  assert.equal(clockOf({ clock: 7 * DAY - 1 }, 2), 1);
  assert.equal(clockOf(undefined, 4), 4);
});

test("the next round is lit and the ones before it are past", () => {
  const round = roundsOf(race, at(2, 17));
  assert.deepEqual([round.left, round.day, round.weekday, round.running, round.open], [3600, 0, 2, false, false]);
  assert.deepEqual(round.times, [{ text: "09:00", lit: false, past: true }, { text: "18:00", lit: true, past: false }, { text: "20:00", lit: false, past: false }]);
});

test("the button opens before a round, stays while it runs, and closes after it", () => {
  assert.equal(roundsOf(race, at(2, 17, 49)).open, false);
  assert.equal(roundsOf(race, at(2, 17, 50)).open, true);
  assert.deepEqual([roundsOf(race, at(2, 18)).running, roundsOf(race, at(2, 18)).open], [true, true]);
  assert.equal(roundsOf(race, at(2, 18, 30) - 1).running, true);
  assert.deepEqual([roundsOf(race, at(2, 18, 30)).running, roundsOf(race, at(2, 18, 30)).left], [false, 5400]);
});

test("after the last round of a day the next day that is on comes", () => {
  const late = roundsOf(race, at(6, 23));
  assert.deepEqual([late.left, late.day, late.weekday, late.times.map((time) => time.past)], [10 * 3600, 1, 0, [false, false, false]]);
  const weekend = roundsOf({ ...race, days: [4, 5] }, at(5, 23));
  assert.deepEqual([weekend.day, weekend.weekday], [6, 4]);
  const once = roundsOf({ ...race, times: [600], days: [3] }, at(3, 11));
  assert.deepEqual([once.day, once.weekday, once.left], [7, 3, 7 * DAY - 3600]);
  assert.equal(roundsOf({ ...race, days: [] }, 0), null);
});

test("a round that goes on past midnight is still running", () => {
  const night = roundsOf({ ...race, times: [1430], lasts: 60 }, at(0, 0, 20));
  assert.deepEqual([night.running, night.weekday], [true, 6]);
});

test("planned matches are one card for each mode, with a day when it is not today", () => {
  const modes = { gangs: { label: "Gangs", text: "Two", icon: "swords", does: "look" } };
  const days = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
  const battles = [{ mode: "gangs", left: 50 }, { mode: "gangs", left: 3600, note: "Final" }, { mode: "gangs", left: 2 * DAY }, { mode: "other", left: 3600 }];
  const cards = cardsOf([], battles, modes, at(6, 20), 100, days);
  assert.equal(cards.length, 1);
  assert.deepEqual([cards[0].left, cards[0].text, cards[0].open, cards[0].times.map((time) => time.text), cards[0].times.map((time) => time.lit)], [3500, "Final", true, ["20:58", "Tu 19:58"], [true, false]]);
  assert.deepEqual([cards[0].id, cards[0].does], ["match:gangs", "look"]);
});

test("a match in more than six days has the day of the month with it", () => {
  const days = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
  const wednesday = new Date(2026, 11, 30, 12, 0, 0).getTime();
  const battles = [{ mode: "gangs", left: 6 * DAY }, { mode: "gangs", left: 7 * DAY }, { mode: "gangs", left: 13 * DAY }];
  const [card] = cardsOf([], battles, { gangs: { label: "Gangs" } }, at(2, 12), 0, days, wednesday);
  assert.deepEqual(card.times.map((time) => time.text), ["Tu 12:00", "We 6, 12:00", "Tu 12, 12:00"]);
  const [late] = cardsOf([], battles.slice(1), { gangs: { label: "Gangs" } }, at(2, 12), 0, days, wednesday);
  assert.deepEqual([waitOf(late), late.date], ["date", 6]);
});

test("the day of the month is the one of the server, also across midnight and the week", () => {
  const late = new Date(2026, 11, 30, 23, 0, 0).getTime();
  assert.deepEqual([dateOf(at(2, 23), 0, late), dateOf(at(3, 5), 0, late), dateOf(at(2, 20), 8, late)], [30, 31, 7]);
  const sunday = new Date(2027, 0, 3, 23, 0, 0).getTime();
  assert.equal(dateOf(at(0, 1), 0, sunday), 4);
});

test("a round after midnight counts down and is not only tomorrow", () => {
  const card = (left, day, running = false) => ({ left, day, running });
  assert.deepEqual([waitOf(card(600, 1)), waitOf(card(7 * 3600, 1)), waitOf(card(80000, 0)), waitOf(card(3 * DAY, 3)), waitOf(card(-5, 0, true))], ["starts", "tomorrow", "starts", "weekday", "running"]);
});

test("a choice that is refused goes back to the last one that was taken", async () => {
  const answers = [];
  const pick = chooser(() => new Promise((done) => answers.push((ok) => done({ ok }))));
  const line = { id: "set:hud", value: 1 };
  const first = pick(line, 2);
  const second = pick(line, 1);
  answers[0](false);
  answers[1](false);
  assert.deepEqual([await first, await second, line.value], [false, true, 1]);
  const third = pick(line, 2);
  answers[2](true);
  assert.deepEqual([await third, line.value], [false, 2]);
  const fourth = pick(line, 1);
  answers[3](false);
  assert.deepEqual([await fourth, line.value], [true, 2]);
});

test("what comes first stands first, and cards keep their place while the light goes on", () => {
  const cards = [{ key: "a", left: 50 }, { key: "b", left: 20 }, { key: "c", left: -5, running: true }];
  const order = orderOf(cards);
  assert.deepEqual([order, litOf(cards)], [["c", "b", "a"], "c"]);
  const later = [{ key: "a", left: 5 }, { key: "b", left: 900 }, { key: "c", left: 700 }, { key: "d", left: 1 }];
  assert.deepEqual([ordered(later, order).map((card) => card.key), litOf(later), litOf([])], [["c", "b", "a", "d"], "d", ""]);
});

test("a reward gets ready while the window is open, and not while the time stands still", () => {
  const rewards = { seconds: 3590, list: [{ minutes: 30, state: "taken" }, { minutes: 60, state: "open" }, { minutes: 120, state: "open" }] };
  assert.deepEqual(discsOf(rewards, 0).map((disc) => disc.state), ["taken", "open", "open"]);
  assert.deepEqual(discsOf(rewards, 10).map((disc) => [disc.state, disc.part]), [["taken", 1], ["ready", 1], ["open", 0]]);
  assert.equal(discsOf({ ...rewards, still: true }, 900)[1].state, "open");
  assert.deepEqual(discsOf(undefined, 5), []);
});

test("a locked reward never gets ready", () => {
  const [disc] = discsOf({ seconds: 9000, list: [{ minutes: 60, state: "locked" }] }, 100);
  assert.deepEqual([disc.state, disc.part], ["locked", 0]);
});

test("pages with nothing on them are not in the row", () => {
  const parts = { rail: [{ id: "home", page: "home" }, { id: "news", page: "news" }, { id: "travel" }], categories: [{ name: "shops", buttons: [1] }, { name: "empty", buttons: [] }] };
  assert.deepEqual(pagesOf(parts, { overview: true }), ["home", "shops", "news"]);
  assert.deepEqual(pagesOf({}, { overview: false }), []);
});

test("a picture is a file of the config or an address of its own", () => {
  const images = { path: "nui://raven_hub/images", ext: ".webp" };
  assert.equal(pictureOf("summer night", images), "nui://raven_hub/images/summer%20night.webp");
  assert.equal(pictureOf("https://example.com/a.png", images), "https://example.com/a.png");
  assert.deepEqual([pictureOf("", images), pictureOf("a", undefined)], ["", ""]);
});

test("letters are counted as the server counts them", () => {
  assert.deepEqual([letters("  a \n\n b "), letters("ช่วย"), letters(""), letters("\u{1F600}")], [3, 4, 0, 1]);
});
