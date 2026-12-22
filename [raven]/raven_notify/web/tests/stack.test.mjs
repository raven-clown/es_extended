import { test } from "node:test";
import assert from "node:assert/strict";
import { createStack } from "../src/lib/stack.js";

function setup(rules = {}) {
  const world = { now: 0, timers: [], gone: [], id: 0 };
  const stack = createStack({
    now: () => world.now,
    setTimer: (fn, ms) => {
      const timer = { at: world.now + ms, fn };
      world.timers.push(timer);
      return timer;
    },
    clearTimer: (timer) => {
      world.timers = world.timers.filter((t) => t !== timer);
    },
    gone: (list) => world.gone.push(...list),
    exitTime: 100,
  });
  stack.configure({ max: 2, maxWaiting: 2, ...rules });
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
  let serial = 0;
  world.push = (text, extra = {}, own = false) => {
    serial += 1;
    stack.push({ id: `n${serial}`, kind: "info", text, duration: 1000, position: "top-right", ...extra }, serial, own);
    return serial;
  };
  world.item = (count, extra = {}) =>
    world.push(undefined, { item: { name: "bread", label: "Bread", count }, position: "bottom-right", ...extra });
  world.texts = () => stack.view().filter((e) => e.open).map((e) => e.note.text);
  return { stack, world };
}

test("a message leaves when its time is up and is reported once", () => {
  const { stack, world } = setup();
  const serial = world.push("a");
  world.wait(999);
  assert.deepEqual(world.texts(), ["a"]);
  world.wait(1);
  assert.deepEqual([world.texts(), world.gone, stack.view().length], [[], [serial], 1]);
  world.wait(100);
  assert.equal(stack.view().length, 0);
});

test("the next one waits for room and its time starts when it shows", () => {
  const { stack, world } = setup();
  for (const text of ["a", "b", "c"]) world.push(text);
  assert.deepEqual([world.texts(), stack.waiting()], [["a", "b"], 1]);
  world.wait(1100);
  assert.deepEqual([world.texts(), stack.waiting()], [["c"], 0]);
  world.wait(999);
  assert.deepEqual(world.texts(), ["c"]);
});

test("too many waiting drops the oldest of them", () => {
  const { stack, world } = setup();
  for (const text of ["a", "b", "c", "d", "e"]) world.push(text);
  assert.deepEqual([stack.waiting(), world.gone], [2, [3]]);
  world.wait(1100);
  assert.deepEqual(world.texts(), ["d", "e"]);
});

test("replace closes the oldest for the new one", () => {
  const { stack, world } = setup({ whenFull: "replace" });
  for (const text of ["a", "b", "c"]) world.push(text);
  assert.deepEqual([world.texts(), stack.waiting(), world.gone], [["b", "c"], 0, [1]]);
});

test("positions do not take room from each other", () => {
  const { world } = setup();
  world.push("a");
  world.push("b");
  world.push("c", { position: "top-left" });
  assert.deepEqual(world.texts(), ["a", "b", "c"]);
});

test("the same message counts up and starts over", () => {
  const { stack, world } = setup();
  world.push("a");
  world.wait(900);
  world.push("a");
  world.wait(900);
  const [entry] = stack.view();
  assert.deepEqual([stack.view().length, entry.count, entry.open], [1, 2, true]);
  world.wait(100);
  assert.deepEqual(world.gone, [1, 2]);
});

test("removing one of the same leaves the others", () => {
  const { stack, world } = setup();
  world.push("a");
  world.push("a");
  stack.remove(1);
  assert.deepEqual([stack.view()[0].count, world.gone], [1, [1]]);
  stack.remove(2);
  assert.deepEqual([world.texts(), world.gone], [[], [1, 2]]);
});

test("a message with its own id is changed, not counted", () => {
  const { stack, world } = setup();
  world.push("a", { id: "x" }, true);
  world.push("a", {});
  assert.equal(stack.view().length, 2);
  world.wait(500);
  world.push("b", { id: "x" }, true);
  assert.deepEqual([world.texts(), world.gone], [["b", "a"], [1]]);
  world.wait(500);
  assert.deepEqual(world.texts(), ["b"]);
});

test("a message that waits can be changed and removed too", () => {
  const { stack, world } = setup();
  world.push("a");
  world.push("b");
  world.push("c", { id: "x" }, true);
  world.push("d", { id: "x" }, true);
  assert.equal(stack.waiting(), 1);
  world.push("e", { id: "y" }, true);
  stack.remove(5);
  assert.deepEqual([stack.waiting(), world.gone], [1, [3, 5]]);
  world.wait(1100);
  assert.deepEqual(world.texts(), ["d"]);
});

test("the same message counts while it waits, and changing one by its id changes the card", () => {
  const { stack, world } = setup();
  for (const text of ["a", "b", "c", "c"]) world.push(text);
  assert.equal(stack.waiting(), 1);
  world.wait(1100);
  assert.deepEqual(stack.view().map((e) => [e.note.text, e.count]), [["c", 2]]);
  world.push("changed", { id: "n3" }, true);
  assert.deepEqual(stack.view().map((e) => [e.note.text, e.count]), [["changed", 1]]);
  assert.deepEqual(world.gone, [1, 2, 3, 4]);
});

test("messages that stay do not block the others and have their own limit", () => {
  const { world } = setup();
  world.push("s1", { duration: false });
  world.push("s2", { duration: false });
  world.push("a");
  assert.deepEqual(world.texts(), ["s1", "s2", "a"]);
  world.push("s3", { duration: false });
  assert.deepEqual(world.texts(), ["s2", "a", "s3"]);
  world.wait(100000);
  assert.deepEqual(world.texts(), ["s2", "s3"]);
});

test("the same item adds up, getting and losing stay apart", () => {
  const { stack, world } = setup({ items: { max: 6, merge: true } });
  world.item(1);
  world.item(2);
  world.item(-1);
  assert.deepEqual(stack.view().map((e) => e.note.item.count), [3, -1]);
});

test("items stay single when merging is off", () => {
  const { stack, world } = setup({ items: { max: 6, merge: false } });
  world.item(1);
  world.item(1);
  assert.equal(stack.view().length, 2);
});

test("the time stands still while hidden", () => {
  const { stack, world } = setup();
  world.push("a");
  world.wait(400);
  stack.pause(true);
  world.push("b");
  world.wait(60000);
  assert.deepEqual(world.texts(), ["a", "b"]);
  stack.pause(false);
  world.wait(600);
  assert.deepEqual(world.texts(), ["b"]);
  world.wait(400);
  assert.deepEqual(world.texts(), []);
});

test("a thousand messages at once leave nothing behind", () => {
  const { stack, world } = setup({ maxWaiting: 20 });
  for (let i = 0; i < 1000; i++) world.push(`m${i}`);
  assert.equal(stack.waiting(), 20);
  world.wait(60000);
  assert.deepEqual([stack.view().length, stack.waiting(), new Set(world.gone).size, world.gone.length], [0, 0, 1000, 1000]);
});

test("new messages do not take the room of the ones that wait", () => {
  const { stack, world } = setup();
  for (const text of ["a", "b", "c"]) world.push(text);
  world.wait(1000);
  world.push("d");
  assert.equal(stack.waiting(), 2);
  world.wait(100);
  assert.deepEqual(world.texts(), ["c", "d"]);
});

test("a message sent all the time does not pile up", () => {
  const { stack, world } = setup();
  for (let i = 0; i < 500; i++) world.push("a");
  assert.deepEqual([stack.view()[0].count, world.gone.length], [500, 480]);
  world.wait(1000);
  assert.deepEqual([new Set(world.gone).size, world.gone.length], [500, 500]);
});
