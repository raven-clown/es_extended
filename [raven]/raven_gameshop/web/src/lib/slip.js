const SIDE = 1500;
const FILE_MOST = 12 * 1024 * 1024;

function pixels(image, area, scale) {
  const canvas = document.createElement("canvas");
  canvas.width = Math.max(1, Math.round(area.w * scale));
  canvas.height = Math.max(1, Math.round(area.h * scale));
  const paper = canvas.getContext("2d", { willReadFrequently: true });
  paper.fillStyle = "#fff";
  paper.fillRect(0, 0, canvas.width, canvas.height);
  paper.drawImage(image, area.x, area.y, area.w, area.h, 0, 0, canvas.width, canvas.height);
  return paper.getImageData(0, 0, canvas.width, canvas.height);
}

export function areasOf(width, height) {
  const w = width / 2;
  const h = height / 3;
  const out = [{ x: 0, y: 0, w: width, h: height }];
  for (const y of [2, 1, 0]) for (const x of [1, 0]) out.push({ x: Math.max(0, x * w - w * 0.15), y: Math.max(0, y * h - h * 0.15), w: w * 1.15, h: h * 1.15 });
  return out;
}

export async function readSlip(blob) {
  if (!blob || !blob.type.startsWith("image/") || blob.size > FILE_MOST) return null;
  const [{ default: jsQR }, image] = await Promise.all([import("jsqr"), createImageBitmap(blob)]);
  try {
    for (const area of areasOf(image.width, image.height)) {
      const { data, width, height } = pixels(image, area, Math.min(2.5, SIDE / Math.max(area.w, area.h)));
      const found = jsQR(data, width, height, { inversionAttempts: "dontInvert" });
      if (found?.data) return found.data;
      await new Promise((next) => setTimeout(next));
    }
  } finally {
    image.close();
  }
  return null;
}

export function pictureOf(transfer) {
  for (const item of transfer?.items ?? []) if (item.kind === "file" && item.type.startsWith("image/")) return item.getAsFile();
  return [...(transfer?.files ?? [])].find((file) => file.type.startsWith("image/")) ?? null;
}

export function kindOf(text, voucher) {
  text = String(text ?? "").trim();
  if (!text) return 0;
  if (voucher) return 3;
  return /^https?:\/\//i.test(text) ? 2 : 1;
}
