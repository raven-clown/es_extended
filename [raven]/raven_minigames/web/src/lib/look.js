const VARS = { accent: "--accent", success: "--ok", warning: "--warn", danger: "--red", text: "--text", panel: "--panel" };

const WITH_RGB = { accent: "--accent-rgb", success: "--ok-rgb", warning: "--warn-rgb", danger: "--red-rgb" };

function rgbOf(color) {
  const probe = document.createElement("span");
  probe.style.color = color;
  document.body.appendChild(probe);
  const parts = getComputedStyle(probe).color.match(/[\d.]+/g);
  probe.remove();
  return parts ? parts.slice(0, 3).join(", ") : null;
}

export function applyLook(look, margin) {
  const root = document.documentElement.style;
  const scale = Number(look?.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look?.colors || {})) {
    if (!VARS[name] || typeof value !== "string" || !CSS.supports("color", value)) continue;
    root.setProperty(VARS[name], value);
    const rgb = WITH_RGB[name] && rgbOf(value);
    if (rgb) root.setProperty(WITH_RGB[name], rgb);
  }
  for (const [axis, name] of [["x", "--mx"], ["y", "--my"]]) {
    const value = Number(margin?.[axis]);
    if (Number.isFinite(value)) root.setProperty(name, String(value));
  }
}

export function colorOf(value) {
  if (VARS[value]) return `var(${VARS[value]})`;
  return typeof value === "string" && CSS.supports("color", value) ? value : "var(--accent)";
}
