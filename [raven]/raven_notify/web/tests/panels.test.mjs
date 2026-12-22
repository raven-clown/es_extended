import { test } from "node:test";
import assert from "node:assert/strict";
import { clock } from "../src/lib/clock.js";
import { createPanels } from "../src/lib/panels.js";

function setup() {
  const world = { now: 0, timers: [], gone: [] };
  const panels = createPanels({
    now: () => world.now,
    setTimer: (fn, ms) => {
      const timer = { at: world.now + ms, fn };
      world.timers.push(timer);
      return timer;
    },
    clearTimer: (timer) => {
      world.timers = world.timers.filter((t) => t !== timer);
    },
    announceGone: (list) => world.gone.push(...list),
    exitTime: 100,
  });
  world.wait = (ms) => {
    const end = world.now + ms;
    for (;;) {
      const next = world.timers.filter((t) => t.at <= end).sort((a, b) => a.at - b.at)[0];
      if (!next) break;
      world.timers = world.timers.filter((t) => t !== next);
      world.now = next.at;
      next.fn();
    }
    world.now = end;
  };
  world.open = (part) =>
    panels
      .view()
      .filter((v) => v.part === part && v.entry.open)
      .map((v) => v.entry.note);
  return { world, panels };
}

const announcement = (serial, text = `t${serial}`) => ({ serial, text, duration: 1000, position: "top-center", kind: "info" });

test("a clock with and without hours", () => {
  assert.deepEqual([0, 9.9, 61, 3599, 3600, 7325, -5, NaN].map(clock), ["00:00", "00:09", "01:01", "59:59", "1:00:00", "2:02:05", "00:00", "00:00"]);
});

test("announcements wait for room and the game hears when each is gone", () => {
  const { world, panels } = setup();
  for (let i = 1; i <= 3; i++) panels.announce(announcement(i));
  assert.deepEqual(world.open("announce").map((n) => n.text), ["t1", "t2"]);
  world.wait(1200);
  assert.deepEqual(world.open("announce").map((n) => n.text), ["t3"]);
  world.wait(5000);
  assert.deepEqual([world.gone.sort(), world.timers.length], [[1, 2, 3], 0]);
});

test("announcements stand still while hidden, a countdown does not", () => {
  const { world, panels } = setup();
  panels.announce(announcement(1));
  panels.countdown({ id: "a", seconds: 5, position: "top-center" });
  panels.pause(true);
  world.wait(10000);
  assert.deepEqual([world.open("announce").length, world.open("countdown").length], [1, 0]);
  panels.pause(false);
  world.wait(2000);
  assert.equal(world.open("announce").length, 0);
});

test("a countdown is replaced by its id and stopped by it", () => {
  const { world, panels } = setup();
  panels.countdown({ id: "a", seconds: 45, of: 60, position: "top-center" });
  panels.countdown({ id: "a", seconds: 90, position: "top-center" });
  assert.deepEqual(world.open("countdown").map((n) => [n.of, n.ends]), [[90, 90000]]);
  panels.countdownStop("b");
  assert.equal(world.open("countdown").length, 1);
  panels.countdownStop("a");
  assert.equal(world.open("countdown").length, 0);
});

test("one prompt changes in place", () => {
  const { world, panels } = setup();
  panels.prompt({ text: "one", position: "bottom-center" });
  panels.prompt({ text: "two", position: "bottom-center" });
  assert.deepEqual(world.open("prompt").map((n) => n.text), ["two"]);
  panels.prompt(undefined);
  panels.prompt(undefined);
  assert.equal(world.open("prompt").length, 0);
});

test("a progress bar shows how it ended, a late answer of an old one changes nothing", () => {
  const { world, panels } = setup();
  panels.progress({ serial: 1, label: "Search", duration: 1000, position: "bottom-center" });
  world.wait(5000);
  assert.equal(world.open("progress").length, 1);
  panels.progressEnd(9, true);
  assert.equal(world.open("progress")[0].done, undefined);
  panels.progressEnd(1, false);
  assert.equal(world.open("progress")[0].done, false);
  panels.progress({ serial: 2, label: "Next", duration: 1000, position: "bottom-center" });
  world.wait(1000);
  assert.deepEqual(world.open("progress").map((n) => n.label), ["Next"]);
});
