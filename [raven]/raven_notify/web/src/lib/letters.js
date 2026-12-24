// Marks above and below a letter take no room, a Thai text would count as much longer than it looks
const MARKS = /\p{M}/gu;
const LONGEST_WORD = 24;

export function lengthOf(text) {
  return [...String(text ?? "").replace(MARKS, "")].length;
}

// How large a text can be: "big", "mid" or "long"
export function sizeOf(text, big = 22, mid = 60) {
  const length = lengthOf(text);
  return length <= big ? "big" : length <= mid ? "mid" : "long";
}

let words;
function segmenter() {
  if (words === undefined) words = typeof Intl !== "undefined" && Intl.Segmenter ? new Intl.Segmenter("th", { granularity: "word" }) : null;
  return words;
}

// The same for a text that parse has read. One that starts with a key or has colours of its own stays whole
export function firstPart(parts) {
  if (!parts[0]?.text || parts.some((part) => part.color)) return ["", parts];
  const [word, rest] = firstWord(parts[0].text);
  return [word, rest ? [{ ...parts[0], text: rest }, ...parts.slice(1)] : parts.slice(1)];
}

// The first word and what comes after it. Thai has no spaces, so the browser says where a word ends
export function firstWord(text, tool = segmenter()) {
  const source = String(text ?? "");
  let word = "";
  if (tool) {
    for (const part of tool.segment(source)) {
      word += part.segment;
      if (part.isWordLike) break;
    }
  } else {
    word = source.match(/^\s*\S+/)?.[0] || "";
  }
  if (lengthOf(word) > LONGEST_WORD) return ["", source];
  return [word, source.slice(word.length)];
}
