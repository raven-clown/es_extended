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
