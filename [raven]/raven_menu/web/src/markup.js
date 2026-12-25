// Texts of scripts carry <span style="color:...">, <b> and <br>. They are read here into plain pieces and never reach the page as HTML

// A tag ends where the next one starts. Without that every "<" would be read to the end of the text
const TAG = /<(\/?)([a-z][a-z0-9]*)\b((?:"[^"]*"|'[^']*'|[^'"<>])*)>/gi;
// What stands inside of these was never meant to be read. One without an end takes the rest of the text with it
const SILENT = /<(script|style|iframe|svg|template|noscript)\b[^>]*(?:>[\s\S]*?(?:<\/\1\s*>|$)|$)|<!--[\s\S]*?(?:-->|$)/gi;
const COLOR = /^(#[0-9a-f]{3,8}|[a-z]{3,30}|(?:rgb|hsl)a?\([\d\s.,%/]{1,60}\))$/i;
const ENTITIES = { amp: "&", lt: "<", gt: ">", quot: '"', apos: "'", nbsp: "\u00a0" };

const decode = (text) =>
  text.replace(/&(#x[0-9a-f]{1,6}|#\d{1,7}|[a-z]{2,6});/gi, (whole, name) => {
    if (name[0] !== "#") return ENTITIES[name.toLowerCase()] ?? whole;
    const code = /^#x/i.test(name) ? parseInt(name.slice(2), 16) : Number(name.slice(1));
    return code > 0 && code <= 0x10ffff ? String.fromCodePoint(code) : whole;
  });

function colorOf(attributes) {
  const style = /\bstyle\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))/i.exec(attributes);
  if (!style) return null;
  const found = /(?:^|;)\s*color\s*:\s*([^;]+)/i.exec(style[1] ?? style[2] ?? style[3]);
  const color = found?.[1].replace(/!important/i, "").trim();
  return color && COLOR.test(color) ? color : null;
}

// [{ text, color, bold } | { line: true }]. Without colors only the words are left
export function read(source, colors = true) {
  const text = String(source ?? "").replace(SILENT, "");
  const out = [];
  // The colour inside of every open span, and how many of the bold ones are open
  const spans = [];
  const bold = { b: 0, strong: 0 };
  const color = () => spans[spans.length - 1] ?? null;
  let at = 0;
  const say = (part) => {
    if (!part) return;
    const piece = { text: decode(part) };
    if (colors && color()) piece.color = color();
    if (colors && bold.b + bold.strong > 0) piece.bold = true;
    out.push(piece);
  };
  for (const tag of text.matchAll(TAG)) {
    say(text.slice(at, tag.index));
    at = tag.index + tag[0].length;
    const name = tag[2].toLowerCase();
    if (name === "br") out.push(colors ? { line: true } : { text: " " });
    else if (name === "span") tag[1] ? spans.pop() : spans.push(colorOf(tag[3]) ?? color());
    else if (name === "b" || name === "strong") bold[name] = Math.max(0, bold[name] + (tag[1] ? -1 : 1));
  }
  say(text.slice(at));
  return out;
}

export const plain = (source) => read(source, false).map((piece) => piece.text).join("");

// A cell of a table: [{ text } | { button, value }]. A button is written {{label|value}}
export function cell(source, buttons = true) {
  const text = String(source ?? "");
  const out = [];
  const say = (part) => part.trim() && out.push({ text: part.trim() });
  let at = 0;
  while (buttons) {
    const from = text.indexOf("{{", at);
    const bar = from < 0 ? -1 : text.indexOf("|", from + 2);
    const end = bar < 0 ? -1 : text.indexOf("}}", bar + 1);
    if (end < 0) break;
    say(text.slice(at, from));
    out.push({ button: text.slice(from + 2, bar), value: text.slice(bar + 1, end) });
    at = end + 2;
  }
  say(text.slice(at));
  return out;
}

// A script can name the columns with buttons, counted from 1. Without that all of them may have some
export const mayPress = (columns, i) => (columns ?? null) === null || (Array.isArray(columns) && columns.includes(i + 1));

// The plain names were chosen for a white page, on dark glass they are hard to read
const TUNED = { red: "#ff5d5d", green: "#3ecf8e", blue: "#5cc9ff", orange: "#f5a545", yellow: "#f5d045", purple: "#b48cff", black: "#8d94a6" };

export function write(node, source, colors) {
  node.textContent = "";
  for (const piece of read(source, colors)) {
    if (piece.line) {
      node.append(document.createElement("br"));
    } else if (piece.color || piece.bold) {
      const part = document.createElement(piece.bold ? "b" : "span");
      if (piece.color) part.style.color = TUNED[piece.color.toLowerCase()] ?? piece.color;
      part.textContent = piece.text;
      node.append(part);
    } else {
      node.append(piece.text);
    }
  }
}
