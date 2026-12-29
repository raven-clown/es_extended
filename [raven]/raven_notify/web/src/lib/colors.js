// The letters on a lit button: the accent, more than half way to white
export const litOf = (rgb) => `rgb(${rgb.map((part) => Math.round(part + (255 - part) * 0.56)).join(", ")})`;

export const partsOf = (color) => {
  const parts = String(color).match(/[\d.]+/g);
  return parts && parts.length >= 3 ? parts.slice(0, 3).map(Number) : null;
};

// Whatever way the owner wrote the color, the page needs its three parts as well
export function read(color) {
  const probe = document.createElement("span");
  probe.style.color = color;
  if (!probe.style.color) return null;
  document.body.append(probe);
  const parts = partsOf(getComputedStyle(probe).color);
  probe.remove();
  return parts;
}
