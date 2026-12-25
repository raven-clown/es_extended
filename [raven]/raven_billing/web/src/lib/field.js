import { digits, num } from "./format.js";

// Writes 25,000 while somebody types 25000 and leaves the cursor where it was
export function readNumber(node) {
  const after = node.value.slice(node.selectionEnd).replace(/\D/g, "").length;
  const plain = digits(node.value);
  const text = plain ? num(plain) : "";
  node.value = text;
  let place = text.length;
  for (let left = after; left > 0 && place > 0; place -= 1) if (/\d/.test(text[place - 1])) left -= 1;
  node.setSelectionRange(place, place);
  return Number(plain) || 0;
}
