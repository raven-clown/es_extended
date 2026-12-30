import assert from "node:assert/strict";
import { test } from "node:test";
import { along, clock, date, hms, hours, pageOf, played, reach, stateOf, taken } from "../src/lib/rules.js";

const page = (more = {}) => pageOf({ seconds: 3500, left: 1000, days: 3, played: 17900, first: 20815, length: 31, streak: 9, base: 7, pass: false, still: false, ...more }, 5000);

test("codes of the server say what is taken, on which track, and what is on its way", () => {
  assert.deepEqual([...taken([60, -120, 100003, -101010])], [["60:0", false], ["120:0", true], ["3:1", false], ["1010:1", true]]);
  assert.equal(taken({}).size, 0);
  assert.equal(taken(undefined).size, 0);
});

test("the time goes on up to the end of the day and not while they stand still", () => {
  assert.deepEqual(clock(page(), 5000), { seconds: 3500, played: 17900, left: 1000 });
  assert.deepEqual(clock(page(), 105999), { seconds: 3600, played: 18000, left: 900 });
  assert.deepEqual(clock(page(), 9e6), { seconds: 4500, played: 18900, left: 0 });
  assert.deepEqual(clock(page({ still: true }), 105000), { seconds: 3500, played: 17900, left: 900 });
  assert.deepEqual(clock(page(), 0), { seconds: 3500, played: 17900, left: 1000 });
});

test("a reward of today gets ready while the window is open", () => {
  const one = { slot: 60, things: [] };
  assert.equal(stateOf("today", one, false, page(), clock(page(), 5000)), "open");
  assert.equal(stateOf("today", one, false, page(), clock(page(), 105000)), "ready");
  assert.equal(stateOf("today", one, false, page({ today: [60] }), clock(page(), 105000)), "taken");
  assert.equal(stateOf("today", one, false, page({ today: [-60] }), clock(page(), 105000)), "waits");
  assert.equal(stateOf("today", { ...one, premium: true }, false, page(), clock(page(), 105000)), "locked");
  assert.equal(stateOf("today", { ...one, premium: true }, false, page({ pass: true }), clock(page(), 105000)), "ready");
});

test("the calendar counts days or hours, each track on its own", () => {
  const time = clock(page(), 105000);
  assert.equal(stateOf("calendar", { slot: 3, days: 3 }, false, page(), time), "ready");
  assert.equal(stateOf("calendar", { slot: 4, days: 4 }, false, page(), time), "open");
  assert.equal(stateOf("calendar", { slot: 1005, hours: 5 }, false, page(), time), "ready");
  assert.equal(stateOf("calendar", { slot: 3, days: 3 }, true, page({ calendar: [3] }), time), "locked");
  assert.equal(stateOf("calendar", { slot: 3, days: 3 }, true, page({ calendar: [100003] }), time), "taken");
  assert.deepEqual(reach("calendar", { slot: 1005, hours: 5 }, page(), time), [18000, 18000]);
});

test("steps count on from the ones before", () => {
  const time = clock(page(), 5000);
  assert.deepEqual(reach("streak", { slot: 3 }, page(), time), [9, 10]);
  assert.equal(stateOf("streak", { slot: 2 }, false, page(), time), "ready");
  assert.equal(stateOf("streak", { slot: 2 }, false, page({ steps: [9] }), time), "taken");
});

test("the bar of the steps moves evenly between two of them", () => {
  const steps = [{ slot: 3 }, { slot: 7 }, { slot: 14 }, { slot: 30 }];
  assert.equal(along(steps, 0), 0);
  assert.equal(along(steps, 3), 0.25);
  assert.equal(along(steps, 5), 0.375);
  assert.equal(along(steps, 30), 1);
  assert.equal(along(steps, 45), 1);
  assert.equal(along([], 4), 0);
});

test("times and dates read the same everywhere", () => {
  assert.equal(hms(3725), "01:02:05");
  assert.equal(hms(-4), "00:00:00");
  assert.equal(hours(90), "1:30");
  assert.equal(hours(120), "2");
  assert.equal(played(17999), "4.9");
  assert.equal(played(18000), "5");
  assert.equal(date(20815, ["January", "", "", "", "", "", "", "", "", "", "", "December"]), "28 December");
});

test("a page with nothing in it does not break", () => {
  assert.equal(pageOf(null, 0).days, 0);
  assert.equal(stateOf("today", { slot: 60 }, false, pageOf(null, 0), { seconds: 0, played: 0, left: 0 }), "open");
});
