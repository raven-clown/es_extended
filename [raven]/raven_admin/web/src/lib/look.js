const VARS = {
  accent: "--accent",
  success: "--ok",
  warning: "--warn",
  danger: "--dead",
  text: "--text",
  panel: "--glass-panel",
  window: "--frame",
  backdrop: "--scrim",
};

// The announcement and the signs stand on the game and take the color of the window too
const ALSO = { window: "--on-game" };

const WITH_RGB = { accent: "--accent-rgb", danger: "--dead-rgb", success: "--ok-rgb", warning: "--warn-rgb" };

// The light letters on a lit button, more than half way from the accent to white
export function litOf(rgb) {
  return `rgb(${rgb.split(",").map((part) => Math.round(Number(part) + (255 - Number(part)) * 0.56)).join(", ")})`;
}

// What stands on the accent: dark on a light one, white on a dark one
export function onAccent(rgb) {
  const [r, g, b] = rgb.split(",").map((part) => {
    const one = Number(part) / 255;
    return one <= 0.04045 ? one / 12.92 : ((one + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.19 ? "#04121d" : "#ffffff";
}

function rgbOf(color) {
  const probe = document.createElement("span");
  probe.style.color = color;
  document.body.appendChild(probe);
  const parts = getComputedStyle(probe).color.match(/[\d.]+/g);
  probe.remove();
  return parts ? parts.slice(0, 3).join(", ") : null;
}

export function applyLook(look) {
  if (!look || typeof look !== "object") return;
  const root = document.documentElement.style;
  const scale = Number(look.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look.colors || {})) {
    if (!VARS[name] || typeof value !== "string" || !CSS.supports("color", value)) continue;
    root.setProperty(VARS[name], value);
    if (ALSO[name]) root.setProperty(ALSO[name], value);
    const rgb = WITH_RGB[name] && rgbOf(value);
    if (!rgb) continue;
    root.setProperty(WITH_RGB[name], rgb);
    if (name !== "accent") continue;
    root.setProperty("--lit", litOf(rgb));
    root.setProperty("--on-accent", onAccent(rgb));
  }
}
