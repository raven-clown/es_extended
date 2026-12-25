// A PNG of the player becomes the two files the server keeps. It looks at both again, this is only for a clear answer before saving
const MARK = [137, 80, 78, 71, 13, 10, 26, 10];
const LARGEST = 8192;
const MOST_MB = 24;
// How much of the picture has to be see-through
const CLEAR = 0.01;

// Its size, read from the first bytes. The name and the type of a file say nothing
export function headOf(bytes) {
  if (bytes.length < 24 || MARK.some((byte, i) => bytes[i] !== byte)) return null;
  const at = (i) => ((bytes[i] << 24) | (bytes[i + 1] << 16) | (bytes[i + 2] << 8) | bytes[i + 3]) >>> 0;
  return { width: at(16), height: at(20) };
}

// Where the picture goes in a square: as large as it may be, in the middle, never made larger than it is
export function placeIn(width, height, most) {
  const long = Math.max(width, height);
  const side = Math.min(most, long);
  const w = Math.max(1, Math.round((width * side) / long));
  const h = Math.max(1, Math.round((height * side) / long));
  return { side, x: Math.floor((side - w) / 2), y: Math.floor((side - h) / 2), width: w, height: h };
}

export function clearShare(pixels) {
  let clear = 0;
  for (let i = 3; i < pixels.length; i += 4) if (pixels[i] < 128) clear++;
  return pixels.length ? (clear * 4) / pixels.length : 0;
}

export function whyNot(head, rules) {
  if (!head) return "logo_type";
  if (Math.max(head.width, head.height) > LARGEST) return "logo_big";
  return Math.max(head.width, head.height) < rules.least ? "logo_small" : null;
}

function draw(source, most) {
  const at = placeIn(source.width, source.height, most);
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = at.side;
  const g = canvas.getContext("2d");
  g.imageSmoothingQuality = "high";
  g.drawImage(source, at.x, at.y, at.width, at.height);
  return { canvas, g, at };
}

const encode = (canvas) => new Promise((done) => canvas.toBlob(done, "image/png"));

// Returns { name, side, kb, url, big, small } or { why }. url has to be given back with URL.revokeObjectURL
export async function readLogo(file, rules) {
  let source;
  try {
    if (file.size > MOST_MB * 1048576) return { why: "logo_big" };
    const why = whyNot(headOf(new Uint8Array(await file.slice(0, 24).arrayBuffer())), rules);
    if (why) return { why };
    source = await createImageBitmap(file);
    const { canvas, g, at } = draw(source, rules.side);
    if (clearShare(g.getImageData(at.x, at.y, at.width, at.height).data) < CLEAR) return { why: "logo_solid" };
    let big = await encode(canvas);
    // Drawn again a file can get larger than the player made it. One that fits as it is goes as it is
    if (big && big.size > rules.size * 1024 && source.width === source.height && source.width <= rules.side && file.size <= rules.size * 1024) big = file;
    if (!big || big.size > rules.size * 1024) return { why: "logo_big" };
    for (const side of [rules.small, Math.round(rules.small * 0.7), Math.round(rules.small * 0.5)]) {
      const small = await encode(draw(source, side).canvas);
      if (small && small.size <= rules.smallSize * 1024) {
        return { name: file.name, side: at.side, kb: Math.ceil(big.size / 1024), url: URL.createObjectURL(big), big, small };
      }
    }
    return { why: "logo_big" };
  } catch {
    return { why: "logo_type" };
  } finally {
    source?.close?.();
  }
}

// Both files in one piece, with the ticket of the server. Returns { logo } or { why }
export async function sendLogo(up, ticket, { big, small }) {
  try {
    const res = await fetch(`${up}/up/${ticket}`, { method: "POST", body: new Blob([big, small]) });
    const answer = await res.json().catch(() => ({}));
    return res.ok && answer.logo ? { logo: answer.logo } : { why: answer.why || "failed" };
  } catch {
    return { why: "no_answer" };
  }
}
