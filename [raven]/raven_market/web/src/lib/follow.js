const LIT = "#8fdcff";
const BLUE = "10,175,251";

// The letters on a lit button: the accent, more than half way to white
export const litOf = (rgb) => `rgb(${rgb.map((part) => Math.round(part + (255 - part) * 0.56)).join(", ")})`;

const parts = (text) => (String(text).match(/[\d.]+/g) ?? []).slice(0, 3).map(Number);

// What else has to change when custom.css changes the accent. A --lit written there stays
export function litFor(accent, lit) {
  const rgb = parts(accent);
  return rgb.length === 3 && rgb.join() !== BLUE && lit.trim() === LIT ? litOf(rgb) : null;
}

export function follow() {
  const root = document.documentElement;
  const now = getComputedStyle(root);
  const lit = litFor(now.getPropertyValue("--accent-rgb"), now.getPropertyValue("--lit"));
  if (lit) root.style.setProperty("--lit", lit);

  const probe = document.createElement("i");
  probe.style.color = "var(--ticket)";
  document.body.append(probe);
  const ticket = parts(getComputedStyle(probe).color);
  probe.remove();
  if (ticket.length === 3) root.style.setProperty("--ticket-rgb", ticket.join(", "));
}
