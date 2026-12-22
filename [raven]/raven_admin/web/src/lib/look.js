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
    if (name === "accent" || name === "danger") {
      const rgb = rgbOf(value);
      if (rgb) root.setProperty(`${VARS[name]}-rgb`, rgb);
    }
  }
}
