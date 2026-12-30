// A picture from a link: the server loads it, this page makes it small and sends it back with a ticket that works once

const encode = (canvas, quality) => new Promise((done) => canvas.toBlob(done, "image/webp", quality));

/** The square in the middle of a picture */
export const square = (width, height) => {
  const side = Math.min(width, height);
  return { x: (width - side) / 2, y: (height - side) / 2, side };
};

function draw(source, side) {
  const from = square(source.width, source.height);
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = side;
  const g = canvas.getContext("2d");
  g.imageSmoothingQuality = "high";
  g.drawImage(source, from.x, from.y, from.side, from.side, 0, 0, side, side);
  return canvas;
}

async function shrink(source, side, most) {
  const canvas = draw(source, side);
  for (const quality of [0.9, 0.8, 0.68, 0.55, 0.4, 0.25]) {
    const blob = await encode(canvas, quality);
    if (blob && blob.size <= most * 1024) return blob;
  }
  return null;
}

/**
 * @param ask asks the server, gives { value } or { why }
 * @returns {{ url: string } | { why: string }} why is a text, or the key of one
 */
export async function fromLink(url, setup, ask) {
  const key = await ask("link", { url: url.trim() });
  if (key.why) return key;
  let source;
  try {
    const loaded = await fetch(`${setup.api}/in/${key.value}`);
    if (!loaded.ok) return { why: "picture_failed" };
    source = await createImageBitmap(await loaded.blob());
  } catch {
    return { why: "link_type" };
  }
  const small = await shrink(source, setup.side, setup.size);
  source.close?.();
  if (!small) return { why: "link_big" };
  const ticket = await ask("ticket", { bytes: small.size });
  if (ticket.why) return ticket;
  try {
    const kept = await fetch(`${setup.api}/up/${ticket.value}`, { method: "POST", body: small });
    const row = await kept.json().catch(() => ({}));
    return kept.ok && row.name ? { url: `${setup.api}/p/${row.name}.webp` } : { why: row.why || "picture_failed" };
  } catch {
    return { why: "picture_failed" };
  }
}
