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

const RGB = ["accent", "success", "warning", "danger"];

function rgbOf(color) {
  const probe = document.createElement("span");
  probe.style.color = color;
  document.body.appendChild(probe);
  const parts = getComputedStyle(probe).color.match(/[\d.]+/g);
  probe.remove();
  return parts ? parts.slice(0, 3).map(Number) : null;
}

// The letters on a lit button: the accent, more than half way to white
export function litOf(rgb) {
  return `rgb(${rgb.map((part) => Math.round(part + (255 - part) * 0.56)).join(", ")})`;
}

export function applyLook(look) {
  if (!look || typeof look !== "object") return;
  const root = document.documentElement.style;
  const scale = Number(look.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look.colors || {})) {
    if (!VARS[name] || typeof value !== "string" || !CSS.supports("color", value)) continue;
    root.setProperty(VARS[name], value);
    if (RGB.includes(name)) {
      const rgb = rgbOf(value);
      if (rgb) root.setProperty(`${VARS[name]}-rgb`, rgb.join(", "));
      if (rgb && name === "accent") root.setProperty("--lit", litOf(rgb));
    }
  }
}
