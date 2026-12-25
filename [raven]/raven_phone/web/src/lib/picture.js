import { ask, inGame } from "./nui.js";
import { fit } from "./rules.js";
import { phone } from "./phone.svelte.js";

const encode = (canvas, quality) => new Promise((done) => canvas.toBlob(done, "image/webp", quality));

function draw(source, side) {
  const { width, height } = fit(source.width, source.height, side);
  const canvas = document.createElement("canvas");
  Object.assign(canvas, { width, height });
  const g = canvas.getContext("2d");
  g.imageSmoothingQuality = "high";
  g.drawImage(source, 0, 0, width, height);
  return canvas;
}

// As good as it may be, and only smaller when the file would be too large
async function shrink(source, side, most, quality) {
  for (let at = side; at >= 160; at = Math.round(at * 0.8)) {
    const canvas = draw(source, at);
    for (const q of [quality, quality - 0.08, quality - 0.16]) {
      const blob = await encode(canvas, q);
      if (blob && blob.size <= most * 1024) return blob;
    }
  }
  return null;
}

// The server keeps one picture of a player at a time, whichever app sends it
let line = Promise.resolve();
// Makes a picture ready and keeps it, out of a file or a canvas. step is told what happens now, own is true for what the phone made itself.
// Returns { name, width, height, id, created, bytes } or { why }
export function savePicture(...args) {
  const mine = line.then(() => save(...args));
  line = mine.catch(() => {});
  return mine;
}

const AGAIN = ["no_answer", "picture_busy"];
async function ticketFor(...args) {
  for (let left = 2; ; left -= 1) {
    const got = await ask("picture", "ticket", ...args);
    if (!left || !AGAIN.includes(got.why)) return got;
    await new Promise((done) => setTimeout(done, 1200));
  }
}

async function save(from, step = () => {}, own = false) {
  const P = phone.cfg.pictures;
  step("photo_shrinking");
  let source;
  try {
    source = await createImageBitmap(from);
  } catch {
    return { why: "picture_bad" };
  }
  const big = await shrink(source, P.side, P.size, P.quality / 100);
  const small = await shrink(source, P.smallSide, P.smallSize, 0.84);
  source.close?.();
  if (!big || !small) return { why: "picture_big" };
  step("photo_sending");
  const ticket = await ticketFor(big.size, small.size, own);
  if (ticket.why) return ticket;
  if (!inGame) return ticket.value(big, small);
  try {
    const res = await fetch(`${P.api}/up/${ticket.value}`, { method: "POST", body: new Blob([big, small]) });
    const row = await res.json().catch(() => ({}));
    return res.ok && row.name ? row : { why: row.why || "failed" };
  } catch {
    return { why: "no_answer" };
  }
}

export async function saveLink(url, step = () => {}) {
  step("photo_loading");
  const key = await ask("picture", "link", url.trim());
  if (key.why) return key;
  try {
    const res = inGame ? await fetch(`${phone.cfg.pictures.api}/in/${key.value}`) : await fetch(key.value);
    if (!res.ok) return { why: "failed" };
    return await savePicture(await res.blob(), step);
  } catch {
    return { why: "no_answer" };
  }
}

export const pictureOf = (event) => [...(event.clipboardData?.items || [])].find((item) => item.type.startsWith("image/"))?.getAsFile() || null;
