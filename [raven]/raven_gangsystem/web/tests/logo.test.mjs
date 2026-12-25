import { test } from "node:test";
import assert from "node:assert/strict";
import { logoAddress } from "../src/lib/logic.js";
import { clearShare, headOf, placeIn, readLogo, sendLogo, whyNot } from "../src/lib/logo.js";

const RULES = { side: 512, least: 512, size: 512, small: 128, smallSize: 64 };

function head(width, height) {
  const bytes = new Uint8Array(24);
  bytes.set([137, 80, 78, 71, 13, 10, 26, 10]);
  const view = new DataView(bytes.buffer);
  view.setUint32(16, width);
  view.setUint32(20, height);
  return bytes;
}

test("a logo has an address for an uploaded file, a file of the page and a link", () => {
  const config = { logo: { base: "https://gangs.example.com/raven_gangsystem/logo" } };
  assert.equal(logoAddress(config, "/k3f0x9a2m7qd"), "https://gangs.example.com/raven_gangsystem/logo/k3f0x9a2m7qd.png");
  assert.equal(logoAddress(config, "/k3f0x9a2m7qd", true), "https://gangs.example.com/raven_gangsystem/logo/k3f0x9a2m7qd_s.png");
  assert.equal(logoAddress(config, "hawks.webp", true), "logos/hawks.webp");
  assert.equal(logoAddress(config, "https://i.example.com/a.png", true), "https://i.example.com/a.png");
  assert.equal(logoAddress({}, "/k3f0x9a2m7qd"), null);
  assert.equal(logoAddress(config, null), null);
});

test("the size comes from the bytes, and only of a PNG", () => {
  assert.deepEqual(headOf(head(700, 512)), { width: 700, height: 512 });
  assert.deepEqual(headOf(head(4294967295, 1)), { width: 4294967295, height: 1 });
  assert.equal(headOf(head(512, 512).slice(0, 23)), null);
  const jpeg = head(512, 512);
  jpeg.set([255, 216, 255, 224]);
  assert.equal(headOf(jpeg), null);
});

test("a picture sits in the middle of its square and is never made larger", () => {
  assert.deepEqual(placeIn(1024, 1024, 512), { side: 512, x: 0, y: 0, width: 512, height: 512 });
  assert.deepEqual(placeIn(1024, 512, 512), { side: 512, x: 0, y: 128, width: 512, height: 256 });
  assert.deepEqual(placeIn(300, 600, 512), { side: 512, x: 128, y: 0, width: 256, height: 512 });
  assert.deepEqual(placeIn(200, 100, 512), { side: 200, x: 0, y: 50, width: 200, height: 100 });
  assert.equal(placeIn(8192, 1, 512).height, 1);
});

test("why a picture is refused", () => {
  assert.equal(whyNot(null, RULES), "logo_type");
  assert.equal(whyNot({ width: 511, height: 511 }, RULES), "logo_small");
  assert.equal(whyNot({ width: 512, height: 300 }, RULES), null);
  assert.equal(whyNot({ width: 512, height: 8193 }, RULES), "logo_big");
});

test("how much of a picture is see-through", () => {
  assert.equal(clearShare(new Uint8ClampedArray([0, 0, 0, 0, 0, 0, 0, 255])), 0.5);
  assert.equal(clearShare(new Uint8ClampedArray([0, 0, 0, 255])), 0);
  assert.equal(clearShare(new Uint8ClampedArray([])), 0);
});

test("a wrong file is refused before it is drawn", async () => {
  assert.deepEqual(await readLogo(new Blob(["not a picture at all, only text"]), RULES), { why: "logo_type" });
  assert.deepEqual(await readLogo(new Blob([head(100, 100)]), RULES), { why: "logo_small" });
  assert.deepEqual(await readLogo({ size: 25 * 1048576 }, RULES), { why: "logo_big" });
});

test("a file that fits is sent as it is when drawing it again makes it too large", async (t) => {
  const canvas = (size) => ({
    getContext: () => ({ drawImage() {}, getImageData: () => ({ data: new Uint8ClampedArray(8) }) }),
    toBlob(done) { done(new Blob([new Uint8Array(this.width > 128 ? size : 100)])); },
  });
  t.after(() => { delete globalThis.document; delete globalThis.createImageBitmap; });
  const read = (width, drawn) => {
    globalThis.document = { createElement: () => canvas(drawn) };
    globalThis.createImageBitmap = async () => ({ width, height: 512 });
    return readLogo(new File([head(width, 512), new Uint8Array(1000)], "a.png"), RULES);
  };
  assert.equal((await read(512, 5000)).big.size, 5000);
  assert.equal((await read(512, 600 * 1024)).big.size, 1024);
  assert.deepEqual(await read(700, 600 * 1024), { why: "logo_big" });
});

test("sending gives the name of the logo or the reason of the server", async (t) => {
  const files = { big: new Blob(["big"]), small: new Blob(["small"]) };
  const answers = [
    [() => new Response('{"logo":"/logos/a"}'), { logo: "/logos/a" }],
    [() => new Response('{"why":"logo_ticket"}', { status: 403 }), { why: "logo_ticket" }],
    [() => new Response("<html>", { status: 502 }), { why: "failed" }],
    [() => Promise.reject(new TypeError("offline")), { why: "no_answer" }],
  ];
  for (const [answer, expected] of answers) {
    const call = t.mock.method(globalThis, "fetch", async (url, options) => {
      assert.equal(url, "https://x/up/ticket");
      assert.equal(await options.body.text(), "bigsmall");
      return answer();
    });
    assert.deepEqual(await sendLogo("https://x", "ticket", files), expected);
    call.mock.restore();
  }
});
