const USUAL = { value: "#0aaffb", danger: "#ff5d5d" };
const NAMES = { value: "--accent-rgb", danger: "--red-rgb" };

export function rgb(hex) {
  const found = /^#([\da-f]{2})([\da-f]{2})([\da-f]{2})$/i.exec(String(hex));
  return found && found.slice(1).map((two) => parseInt(two, 16)).join(", ");
}

// config.look.lua as variables of the page. A color that is as delivered is left to custom.css
export function variables(look) {
  const scale = Number(look?.scale);
  const all = { "--scale": Math.min(1.6, Math.max(0.6, Number.isFinite(scale) ? scale : 1)) };
  for (const [name, variable] of Object.entries(NAMES)) {
    const color = look?.colors?.[name];
    if (color && color.toLowerCase() !== USUAL[name] && rgb(color)) all[variable] = rgb(color);
  }
  return all;
}

export function dress(look) {
  for (const [name, value] of Object.entries(variables(look))) document.documentElement.style.setProperty(name, value);
}
