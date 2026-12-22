import { test } from "node:test";
import assert from "node:assert/strict";
import { createSounds } from "../src/lib/sound.js";

function setup(refuse = false) {
  const made = [];
  const gone = [];
  const sounds = createSounds({
    gone: (id) => gone.push(id),
    create: (file) => {
      const sound = { file, paused: false, pause() { this.paused = true; }, play: () => (refuse ? Promise.reject(new Error("no")) : Promise.resolve()) };
      made.push(sound);
      return sound;
    },
  });
  return { sounds, made, gone };
}

test("a sound plays with its volume and is forgotten at its end", () => {
  const { sounds, made, gone } = setup();
  sounds.play({ id: "a", file: "../sounds/bell.ogg", volume: 7, loop: true });
  assert.deepEqual([made[0].file, made[0].volume, made[0].loop], ["../sounds/bell.ogg", 1, true]);
  made[0].onended();
  assert.deepEqual([gone, sounds.count()], [["a"], 0]);
});

test("the same id starts over and the old one says nothing any more", () => {
  const { sounds, made, gone } = setup();
  sounds.play({ id: "a", file: "x.ogg" });
  sounds.play({ id: "a", file: "x.ogg" });
  made[0].onended();
  assert.deepEqual([made[0].paused, made[1].paused, gone, sounds.count()], [true, false, [], 1]);
});

test("volume and stop by id", () => {
  const { sounds, made } = setup();
  sounds.play({ id: "a", file: "x.ogg", volume: 0.5 });
  sounds.volume([["a", 0.2], ["b", 1]]);
  assert.equal(made[0].volume, 0.2);
  sounds.stop("b");
  sounds.stop("a");
  assert.deepEqual([made[0].paused, sounds.count()], [true, 0]);
});

test("a file that can not play does not stay behind", async () => {
  const { sounds, gone } = setup(true);
  sounds.play({ id: "a", file: "missing.ogg" });
  sounds.play({ id: "b", file: "" });
  await new Promise((done) => setTimeout(done));
  assert.deepEqual([gone, sounds.count()], [["a"], 0]);
});
