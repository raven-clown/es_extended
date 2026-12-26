// What stands for a side without a logo: its letters on a plain hexagon

export const HEX = [[60, 4], [109, 24], [109, 78], [60, 116], [11, 78], [11, 24]];

const PATH = `M${HEX.map((point) => point.join(" ")).join("L")}Z`;
export const path = PATH;

export function lettersOf(side) {
  const tag = String(side?.tag ?? "").trim();
  if (tag) return [...tag].slice(0, 5).join("");
  return String(side?.name ?? "").split(/\s+/).filter(Boolean).slice(0, 2).map((word) => [...word][0]).join("").toUpperCase();
}

export const letterSize = (text) => [50, 50, 44, 34, 27, 22][Math.min(5, [...text].length)];

export function logoOf(logo) {
  if (typeof logo !== "string" || logo === "") return null;
  return logo.includes("://") || logo.startsWith("data:") ? logo : `https://cfx-nui-raven_gangsystem/html/logos/${encodeURIComponent(logo)}`;
}

function picture(address) {
  return new Promise((done) => {
    if (!address) return done(null);
    const image = new Image();
    image.crossOrigin = "anonymous";
    const stop = setTimeout(() => done(null), 1500);
    image.onload = () => (clearTimeout(stop), done(image));
    image.onerror = () => (clearTimeout(stop), done(null));
    image.src = address;
    return undefined;
  });
}

// The same badge as a square canvas, for the scene of the winner
export async function canvasOf(side, colors, size = 512) {
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = size;
  const pen = canvas.getContext("2d");
  const image = await picture(logoOf(side.logo));
  if (image) {
    const room = size * 0.96;
    const scale = Math.min(room / (image.naturalWidth || size), room / (image.naturalHeight || size));
    const [w, h] = [(image.naturalWidth || size) * scale, (image.naturalHeight || size) * scale];
    pen.drawImage(image, (size - w) / 2, (size - h) / 2, w, h);
    try {
      pen.getImageData(0, 0, 1, 1);
      return canvas;
    } catch {
      // The address does not let a page read it
      canvas.width = size;
    }
  }
  const unit = size / 120;
  const outline = (part) => {
    pen.beginPath();
    for (const [x, y] of HEX) pen.lineTo((60 + (x - 60) * part) * unit, (60 + (y - 60) * part) * unit);
    pen.closePath();
  };
  const fall = pen.createLinearGradient(0, 0, 0, size);
  fall.addColorStop(0, colors.main);
  fall.addColorStop(1, colors.low);
  outline(1);
  pen.fillStyle = "#eaf1fa";
  pen.fill();
  outline(0.92);
  pen.fillStyle = fall;
  pen.fill();
  const text = lettersOf(side);
  pen.fillStyle = "#fff";
  pen.textAlign = "center";
  pen.textBaseline = "middle";
  pen.font = `600 ${letterSize(text) * unit}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`;
  pen.fillText(text, size / 2, 62 * unit);
  return canvas;
}
