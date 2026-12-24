import { test } from "node:test";
import assert from "node:assert/strict";
import * as P from "../src/lib/post.js";

const row = [256 * 60000, 7, "May", false, "Hello", "k3f0x9a2m7qd 900 1200,a1b2c3d4e5f6 1200 900", 4, 1, 2, 3, false, 0, false, 0];

test("a post of the server is read", () => {
  const p = P.readPost(row);
  assert.deepEqual([p.id, p.author, p.name, p.picture, p.liked, p.reposted, p.by, p.to], [256 * 60000, 7, "May", null, true, true, "", ""]);
  assert.equal(p.at, 1767225600000 + 60000);
  assert.deepEqual(p.pictures, [{ name: "k3f0x9a2m7qd", width: 900, height: 1200 }, { name: "a1b2c3d4e5f6", width: 1200, height: 900 }]);
  assert.deepEqual(P.readPictures(""), []);
  assert.deepEqual([p.audience, P.readPost(row.with(13, 2)).audience], [P.FOR_ALL, P.FOR_CLOSE]);
});

test("somebody the player follows is marked, and big numbers get short", () => {
  const p = P.readPost(row.with(9, 5));
  assert.deepEqual([p.liked, p.reposted, p.followed], [true, false, true]);
  assert.deepEqual([P.short(0, "en"), P.short(999, "en"), P.short(1840, "en")], ["0", "999", "1.8K"]);
});

test("the time says how long ago, and a date after a week", () => {
  const at = 1e12;
  assert.deepEqual(P.ago(at, at + 59000), ["now"]);
  assert.deepEqual(P.ago(at, at + 60000 * 59), ["long_minutes", 59]);
  assert.deepEqual(P.ago(at, at + 3600000 * 23.9), ["long_hours", 23]);
  assert.deepEqual(P.ago(at, at + 86400000 * 6.5), ["long_days", 6]);
  assert.equal(P.ago(at, at + 86400000 * 7), null);
});

test("a like goes on and off and never below nothing", () => {
  const p = P.readPost(row);
  assert.deepEqual(P.toggled(p, P.LIKE), { liked: false, likes: 3 });
  assert.deepEqual(P.toggled({ ...p, reposted: false }, P.REPOST), { reposted: true, reposts: 2 });
  assert.deepEqual(P.toggled({ liked: true, likes: 0 }, P.LIKE), { liked: false, likes: 0 });
});

test("only a few words without a picture are large", () => {
  const p = { root: 0, pictures: [], body: "Short" };
  assert.equal(P.isLoud(p), true);
  assert.equal(P.isLoud({ ...p, body: "x".repeat(71) }), false);
  assert.equal(P.isLoud({ ...p, body: "a\nb\nc\nd" }), false);
  assert.equal(P.isLoud({ ...p, root: 5 }), false);
  assert.equal(P.isLoud({ ...p, pictures: [{}] }), false);
});

test("a picture is not too narrow or too flat, a list has each post once", () => {
  assert.equal(P.shape({ width: 100, height: 1000 }), 0.82);
  assert.equal(P.shape({ width: 1000, height: 100 }), 1.9);
  assert.equal(P.shape({ width: 1000, height: 1000 }), 1);
  assert.deepEqual(P.join([1, 2], [2, 3]), [1, 2, 3]);
});

test("answers are asked for from the newest one the server told", () => {
  assert.equal(P.newest([5, 9, 7], 0), 9);
  assert.equal(P.newest([], 9), 9);
});
