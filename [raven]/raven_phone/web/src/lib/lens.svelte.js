// The camera while it has the whole screen. The app in the phone turns it on, everything else is in components/camera/Lens.svelte
export const lens = $state({ on: false });

const CODES = { ENTER: ["Enter", 13], SPACE: ["Space", 32], TAB: ["Tab", 9], BACKSPACE: ["Backspace", 8], ESCAPE: ["Escape", 27], UP: ["ArrowUp", 38], DOWN: ["ArrowDown", 40], LEFT: ["ArrowLeft", 37], RIGHT: ["ArrowRight", 39] };
const SIGNS = { UP: "↑", DOWN: "↓", LEFT: "←", RIGHT: "→", ESCAPE: "Esc" };

// A key by its place and not by its letter, which is another one on a Thai keyboard
export function pressed(e, name) {
  if (!name) return false;
  const [code, number] = CODES[name] || [/\d/.test(name) ? `Digit${name}` : `Key${name}`, name.charCodeAt(0)];
  return e.code === code || e.keyCode === number;
}
export const keyText = (name) => SIGNS[name] || (name.length > 1 ? name[0] + name.slice(1).toLowerCase() : name);
