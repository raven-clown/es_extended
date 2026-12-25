import { test } from "node:test";
import assert from "node:assert/strict";
import * as S from "../src/lib/story.js";
import * as Q from "../src/lib/queue.js";

test("a story of the server is read", () => {
  const s = S.readStory([256 * 60000, 2, "k3f0x9a2m7qd 900 1200", "Hi", 3, 40, ["dQw4w9WgXcQ", "Night", "Two", 42, 15], true, false, 4, 1]);
  assert.deepEqual([s.audience, s.picture.name, s.paper, s.place, s.seen, s.liked, s.count, s.hearts], [2, "k3f0x9a2m7qd", 3, 40, true, false, 4, 1]);
  assert.deepEqual([s.song.id, s.song.start, s.song.clip, S.lasts(s, 7)], ["dQw4w9WgXcQ", 42, 15, 15000]);
  const plain = S.readStory([256, 0, "", "x", 1, 50, false, false, false, 0, 0]);
  assert.deepEqual([plain.picture, plain.song, S.lasts(plain, 7)], [null, null, 7000]);
});

test("stories start at the first new one and lead from person to person", () => {
  assert.equal(S.startAt([{ seen: true }, { seen: false }, { seen: false }]), 1);
  assert.equal(S.startAt([{ seen: true }, { seen: true }]), 0);
  assert.deepEqual([S.turn(0, 2, 1), S.turn(1, 2, 1), S.turn(0, 2, -1)], [{ at: 1 }, { person: 1 }, { person: -1 }]);
});

const songs = ["a", "b", "c", "d"].map((id) => ({ id }));
const ids = (list) => list.map((one) => one.id).join("");

test("a queue starts at the chosen song and mixes the others behind it", () => {
  const plain = Q.queueOf([...songs, songs[0]], "c", false);
  assert.deepEqual([ids(plain.order), plain.at], ["abcd", 2]);
  const mixed = Q.queueOf(songs, "c", true, () => 0);
  assert.deepEqual([mixed.order[0].id, mixed.at, [...ids(mixed.order)].sort().join("")], ["c", 0, "abcd"]);
  assert.deepEqual(Q.queueOf([], "a", false), { list: [], order: [], at: 0 });
  const back = Q.shuffled({ ...mixed, at: 2 }, false);
  assert.deepEqual([ids(back.order), back.order[back.at].id], ["abcd", mixed.order[2].id]);
});

test("next, back, repeat and the end", () => {
  const q = { order: songs, at: 3 };
  assert.deepEqual([Q.step(q, 1, Q.NO), Q.step(q, 1, Q.ALL), Q.step(q, 1, Q.ONE, true), Q.step(q, 1, Q.ONE), Q.step(q, -1, Q.NO)], [null, 0, 3, 0, 2]);
  assert.deepEqual([Q.step({ order: songs, at: 0 }, -1, Q.NO), Q.step({ order: songs, at: 0 }, -1, Q.ALL), Q.step({ order: [], at: 0 }, 1, Q.ALL)], [null, 3, null]);
});

test("a song is put behind the one that plays, and taken out", () => {
  const q = Q.queueOf(songs, "b", false);
  const put = Q.putNext(q, { id: "a" });
  assert.deepEqual([ids(put.order), put.at], ["bacd", 0]);
  assert.deepEqual([ids(Q.putNext(q, { id: "x" }).order), Q.putNext(q, { id: "b" }) === q], ["abxcd", true]);
  const out = Q.takeOut(q, "a");
  assert.deepEqual([ids(out.order), out.at, Q.takeOut(q, "b") === q], ["bcd", 0, true]);
});

test("a length is written with hours only when there are some", () => {
  assert.deepEqual([Q.lengthText(0), Q.lengthText(201.8), Q.lengthText(3723)], ["0:00", "3:21", "1:02:03"]);
});
