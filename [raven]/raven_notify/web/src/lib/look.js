import { isLight, litOf, read } from "./colors.js";

const VARS = { accent: "--accent", success: "--ok", warning: "--warn", danger: "--red", text: "--text", panel: "--panel" };

const inks = new Map();

export function applyLook(look, margin) {
  inks.clear();
  const root = document.documentElement.style;
  const scale = Number(look?.scale);
  if (scale > 0) root.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, scale))));
  for (const [name, value] of Object.entries(look?.colors || {})) {
    if (VARS[name] && typeof value === "string" && CSS.supports("color", value)) root.setProperty(VARS[name], value);
  }
  const accent = look?.colors?.accent && read(look.colors.accent);
  if (accent) {
    root.setProperty("--accent-rgb", accent.join(", "));
    root.setProperty("--lit", litOf(accent));
  }
  const outline = Number(look?.outline ?? NaN);
  if (outline >= 0) root.setProperty("--outline", String(Math.min(1.5, outline)));
  for (const [axis, name] of [["x", "--mx"], ["y", "--my"]]) {
    const value = Number(margin?.[axis]);
    if (Number.isFinite(value)) root.setProperty(name, String(value));
  }
}

// "top" or "bottom" when the progress of a design runs along the edge of the screen, else ""
export function atEdge(design, position) {
  const side = String(position).split("-")[0];
  return design.shade && side !== "middle" ? side : "";
}

export function inkOf(color) {
  if (!inks.has(color)) {
    const rgb = read(color);
    inks.set(color, rgb && isLight(rgb) ? "--ink:#131722;--shade:0.3" : "");
  }
  return inks.get(color);
}

export function colorOf(value) {
  if (VARS[value]) return `var(${VARS[value]})`;
  return typeof value === "string" && CSS.supports("color", value) ? value : "var(--accent)";
}
