import { test } from "node:test";
import assert from "node:assert/strict";
import * as L from "../src/lib/look.js";

const close = (a, b, what) => assert.ok(Math.abs(a - b) < 1e-6, `${what || ""} ${a} ${b}`);

test("the shape comes out of the middle of the game", () => {
  assert.deepEqual(L.middle(1920, 1080, L.SHAPES.upright), { x: 555, y: 0, w: 810, h: 1080 });
  assert.deepEqual(L.middle(1920, 1080, 1), { x: 420, y: 0, w: 1080, h: 1080 });
  const ultra = L.middle(3440, 1440, L.SHAPES.wide);
  assert.deepEqual([ultra.w, ultra.h], [2560, 1440]);
  assert.ok(L.middle(1280, 1024, L.SHAPES.wide).h < 1024);
});

test("two looks make one and nothing leaves its range", () => {
  assert.deepEqual(L.blend(L.PLAIN, L.PLAIN), L.PLAIN);
  assert.equal(L.isPlain(L.blend(L.PLAIN, L.PLAIN)), true);
  const both = L.blend({ light: 1.1, contrast: 1, colour: 0, warm: 0.8, fade: 0.7 }, { light: 2, contrast: 1, colour: 2, warm: 0.8, fade: 0.7 });
  assert.deepEqual([both.colour, both.warm, both.fade], [0, 1, 1]);
  assert.equal(L.isPlain(both), false);
});

test("four quarter turns are none", () => {
  const frame = { x: 0.1, y: 0.2, w: 0.3, h: 0.6 };
  let now = frame;
  for (let i = 0; i < 4; i++) now = L.turned(now);
  for (const k of Object.keys(frame)) close(now[k], frame[k], k);
  const once = L.turned({ x: 0, y: 0, w: 0.25, h: 0.5 });
  assert.deepEqual(once, { x: 0.5, y: 0, w: 0.5, h: 0.25 });
});

test("the frame never leaves the picture and keeps its shape", () => {
  const grips = ["", "n", "e", "s", "w", "ne", "nw", "se", "sw"];
  for (const ratio of [null, 1, 0.5, 1.9])
    for (const grip of grips)
      for (const [dx, dy] of [[0.4, 0.1], [-3, -3], [3, 3], [-0.2, 0.9], [0, 0]]) {
        const start = ratio ? { x: 0.2, y: 0.2, w: 0.3 * Math.min(1, ratio), h: (0.3 * Math.min(1, ratio)) / ratio } : { x: 0.2, y: 0.2, w: 0.5, h: 0.4 };
        const f = L.pull(start, grip, dx, dy, ratio);
        const what = JSON.stringify([ratio, grip, dx, dy, f]);
        assert.ok(f.x >= -1e-9 && f.y >= -1e-9 && f.x + f.w <= 1 + 1e-9 && f.y + f.h <= 1 + 1e-9 && f.w > 0 && f.h > 0, what);
        if (ratio) close(f.w / f.h, ratio, what);
      }
});

test("a tilted picture has no empty corner", () => {
  for (const angle of [-20, -7, 0, 3, 20])
    for (const frame of [{ x: 0, y: 0, w: 1, h: 1 }, { x: 0, y: 0, w: 0.4, h: 0.9 }, { x: 0.6, y: 0.7, w: 0.4, h: 0.3 }]) {
      const s = L.sample(1600, 900, frame, angle);
      const way = (angle * Math.PI) / 180;
      for (const [cx, cy] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) {
        const [px, py] = [(cx * s.w) / 2, (cy * s.h) / 2];
        const [x, y] = [s.x + px * Math.cos(way) - py * Math.sin(way), s.y + px * Math.sin(way) + py * Math.cos(way)];
        assert.ok(x >= -1e-6 && y >= -1e-6 && x <= 1600 + 1e-6 && y <= 900 + 1e-6, JSON.stringify([angle, frame, x, y]));
      }
      close(s.w / s.h, (frame.w * 1600) / (frame.h * 900), "shape");
    }
  assert.deepEqual(L.sample(1600, 900, { x: 0.25, y: 0, w: 0.5, h: 1 }, 0), { x: 800, y: 450, w: 800, h: 900, angle: 0 });
});

test("the zoom is written short and a shape is read from its text", () => {
  assert.deepEqual([0.5, 1, 1.44, 2, 10].map(L.zoomText), ["0.5", "1", "1.4", "2", "10"]);
  assert.deepEqual(["16:9", "1:1", "full", "0:3", "wide", "4:3:2"].map((text) => L.ratio(text, 2)), [16 / 9, 1, 2, null, null, null]);
});

// Where a point of the drawn picture comes from, the way the shader works it out. u and v go from 0 to 1 from the left top
const spot = ({ x, y, w, h, angle }, u, v) => {
  const way = (angle * Math.PI) / 180;
  const [px, py] = [(u - 0.5) * w, (0.5 - v) * h];
  return [x + px * Math.cos(way) - py * Math.sin(way), y - (px * Math.sin(way) + py * Math.cos(way))];
};

test("the frame on the whole picture shows what will be saved", () => {
  for (const angle of [-14, 0, 9])
    for (const frame of [{ x: 0, y: 0, w: 1, h: 1 }, { x: 0.1, y: 0.3, w: 0.5, h: 0.4 }, { x: 0.55, y: 0, w: 0.45, h: 0.8 }]) {
      const all = L.whole(1200, 800, frame, angle);
      const part = L.sample(1200, 800, frame, angle);
      for (const [u, v] of [[0, 0], [1, 0], [0, 1], [1, 1], [0.3, 0.6]]) {
        const a = spot(part, u, v);
        const b = spot(all, frame.x + u * frame.w, frame.y + v * frame.h);
        close(a[0], b[0], "x");
        close(a[1], b[1], "y");
      }
    }
});

test("the camera comes back after a call unless the player went on without it", () => {
  assert.equal(L.comeBack({ seen: true, wanted: true, busy: false }), "wait");
  assert.equal(L.comeBack({ seen: true, wanted: false, busy: false }), "open");
  for (const wanted of [true, false]) {
    assert.equal(L.comeBack({ seen: true, wanted, busy: true }), "no");
    assert.equal(L.comeBack({ seen: false, wanted, busy: false }), "no");
  }
});
