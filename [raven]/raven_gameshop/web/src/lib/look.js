const VARS = {
  accent: "--accent",
  success: "--ok",
  warning: "--warn",
  danger: "--red",
  text: "--text",
  panel: "--glass-panel",
  window: "--frame",
  backdrop: "--scrim",
};

const WITH_RGB = { accent: "--accent-rgb", danger: "--red-rgb", success: "--ok-rgb", warning: "--warn-rgb" };

// The light letters on a lit button, more than half way from the accent to white
export function litOf(rgb) {
  return `rgb(${rgb.split(",").map((part) => Math.round(Number(part) + (255 - Number(part)) * 0.56)).join(", ")})`;
}

function rgbOf(color) {
  const probe = document.createElement("span");
  probe.style.color = color;
  document.body.appendChild(probe);
  const parts = getComputedStyle(probe).color.match(/[\d.]+/g);
  probe.remove();
  return parts ? parts.slice(0, 3).join(", ") : null;
}

const own = new Map();

// The style of one card or banner in a color of its own, with everything that is made from the accent
export function accentOf(color) {
  if (!color) return "";
  if (!own.has(color)) {
    const rgb = CSS.supports("color", color) && rgbOf(color);
    own.set(color, rgb ? `--accent:${color};--accent-rgb:${rgb};--lit:${litOf(rgb)}` : "");
  }
  return own.get(color);
}

export function applyLook(look) {
  if (!look || typeof look !== "object") return;
  const root = document.documentElement.style;
  for (const name of ["--ui-scale", "--lit", "--plate", ...Object.values(WITH_RGB), ...Object.values(VARS)]) root.removeProperty(name);
  const scale = Number(look.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look.colors || {})) {
    if (!VARS[name] || typeof value !== "string" || !CSS.supports("color", value)) continue;
    root.setProperty(VARS[name], value);
    if (name === "panel") root.setProperty("--plate", value);
    const rgb = WITH_RGB[name] && rgbOf(value);
    if (!rgb) continue;
    root.setProperty(WITH_RGB[name], rgb);
    if (name === "accent") root.setProperty("--lit", litOf(rgb));
  }
}
