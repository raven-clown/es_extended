// The place of a key on the keyboard, so every language of the keyboard works

const CODES = {
  SPACE: "Space",
  ENTER: "Enter",
  TAB: "Tab",
  UP: "ArrowUp",
  DOWN: "ArrowDown",
  LEFT: "ArrowLeft",
  RIGHT: "ArrowRight",
  ESCAPE: "Escape",
  BACK: "Backspace",
};
const NAMES = Object.fromEntries(Object.entries(CODES).map(([name, code]) => [code, name]));

export function nameOf(code) {
  if (NAMES[code]) return NAMES[code];
  if (/^Key[A-Z]$/.test(code)) return code.slice(3);
  if (/^(Digit|Numpad)[0-9]$/.test(code)) return code.slice(-1);
  if (code === "NumpadEnter") return "ENTER";
  if (/^Shift/.test(code)) return "SHIFT";
  return null;
}

const LABELS = { SPACE: "Space", ENTER: "Enter", TAB: "Tab", SHIFT: "Shift", ESCAPE: "Esc", BACK: "Backspace" };
export const ARROWS = { UP: 0, RIGHT: 90, DOWN: 180, LEFT: 270 };

export const labelOf = (name) => LABELS[name] || name;
