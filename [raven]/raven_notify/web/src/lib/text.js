// Old scripts write game colour codes (~r~) and a little HTML in their texts. Both become plain pieces of text here,
// nothing a script sends is ever put on the page as HTML

const COLORS = { r: "danger", g: "success", b: "accent", y: "warning", o: "orange", p: "purple", c: "muted", m: "muted", u: "muted" };
const CODES = /~([a-zA-Z]|HUD_[A-Z0-9_]+|INPUT_[A-Z0-9_]+|BLIP_[A-Z0-9_]+)~|<(\/?)(br|b|strong|i|em|u|span|font|p|div|small)\b[^>]*>|\r?\n/gi;

export function parse(text) {
  const out = [];
  let color = null;
  let bold = false;
  let at = 0;
  const source = String(text ?? "");

  const add = (value) => {
    if (!value) return;
    const last = out[out.length - 1];
    if (last && last.color === color && last.bold === bold) last.text += value;
    else out.push({ text: value, color, bold });
  };

  for (const m of source.matchAll(CODES)) {
    add(source.slice(at, m.index));
    at = m.index + m[0].length;
    const code = m[1];
    if (code) {
      const letter = code.toLowerCase();
      if (letter === "n") add("\n");
      else if (letter === "h") bold = !bold;
      else if (letter === "s" || letter === "w") color = null;
      else if (COLORS[letter]) color = COLORS[letter];
      else if (letter.length === 1) add(m[0]);
    } else if (m[3]) {
      const tag = m[3].toLowerCase();
      if (tag === "br") add("\n");
      else if (tag === "b" || tag === "strong") bold = !m[2];
    } else add("\n");
  }
  add(source.slice(at));
  return out;
}
