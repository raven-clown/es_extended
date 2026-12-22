const VARS = { accent: "--accent", success: "--ok", warning: "--warn", danger: "--red", text: "--text", panel: "--panel" };

export function applyLook(look, margin) {
  const root = document.documentElement.style;
  const scale = Number(look?.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look?.colors || {})) {
    if (VARS[name] && typeof value === "string" && CSS.supports("color", value)) root.setProperty(VARS[name], value);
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
