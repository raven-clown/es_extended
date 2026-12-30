const LIT = "#8fdcff";
const BLUE = "10,175,251";

// The letters on a lit button follow the accent of custom.css, more than half way to white. A --lit written there stays
export function litFor(accent, lit) {
  const rgb = (String(accent).match(/[\d.]+/g) ?? []).slice(0, 3).map(Number);
  if (rgb.length !== 3 || rgb.join() === BLUE || lit.trim() !== LIT) return null;
  return `rgb(${rgb.map((part) => Math.round(part + (255 - part) * 0.56)).join(", ")})`;
}

export function follow() {
  const root = document.documentElement;
  const now = getComputedStyle(root);
  const lit = litFor(now.getPropertyValue("--accent-rgb"), now.getPropertyValue("--lit"));
  if (lit) root.style.setProperty("--lit", lit);
}
