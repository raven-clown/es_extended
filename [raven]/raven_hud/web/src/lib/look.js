const USUAL = { accent: "#0aaffb", danger: "#ff5d5d", warning: "#f5b545", good: "#7fe0a4" };
const NAMES = { accent: "--accent-rgb", danger: "--red-rgb", warning: "--warn-rgb", good: "--good-rgb" };

export function rgb(hex) {
  const found = /^#([\da-f]{2})([\da-f]{2})([\da-f]{2})$/i.exec(String(hex));
  return found && found.slice(1).map((two) => parseInt(two, 16)).join(", ");
}

// The dark end of a dial, made from the color it ends in
export const deep = (accent) =>
  (String(accent).match(/[\d.]+/g) ?? [])
    .slice(0, 3)
    .map((one) => Math.round(one * 0.62))
    .join(", ");

// Everything of config.look.lua as variables of the page. A color that is as delivered is left to custom.css
export function variables(look) {
  const all = {
    "--scale": look.scale,
    "--status-left": look.status.left,
    "--status-bottom": look.status.bottom,
    "--status-scale": look.status.scale,
    "--chips-right": look.chips.right,
    "--chips-bottom": look.chips.bottom,
    "--chips-scale": look.chips.scale,
    "--corner-right": look.corner.right,
    "--corner-bottom": look.corner.bottom,
    "--corner-scale": look.corner.scale,
    "--middle-bottom": look.middle.bottom,
    "--middle-scale": look.middle.scale,
    "--panel-scale": look.panel.scale,
  };
  for (const [name, variable] of Object.entries(NAMES)) {
    const color = look.colors[name];
    if (color && color.toLowerCase() !== USUAL[name] && rgb(color)) all[variable] = rgb(color);
  }
  return all;
}

export function dress(look) {
  const root = document.documentElement;
  for (const [name, value] of Object.entries(variables(look))) root.style.setProperty(name, value);
  root.style.setProperty("--accent-deep", deep(getComputedStyle(root).getPropertyValue("--accent-rgb")));
}
