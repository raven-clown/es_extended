// What stands on the plate, worked out from what the game told

export const RANGES = 3;

/** The words the range can show, each keeps its room so the plate never changes its size */
export function wordsOf(texts, now, names = []) {
  const words = [];
  const all = Math.max(RANGES, names.length);
  for (let i = 1; i <= all; i += 1) {
    if (texts[`range_${i}`]) words.push(texts[`range_${i}`]);
  }
  words.push(texts.muted);
  const word = wordOf(texts, now, names);
  if (!words.includes(word)) words.push(word);
  return words;
}

/** The text belongs to the name of a range, its place changes when a script takes one away */
export function wordOf(texts, now, names = []) {
  if (now.muted) return texts.muted;
  if (now.range === 0) return texts.custom;
  const at = names.indexOf(now.rangeName) + 1;
  return (at && texts[`range_${at}`]) || now.rangeName || "";
}

/** How many of the three bars are lit. More ranges than bars share them */
export function barsOf(now) {
  if (now.muted || !now.range) return now.muted ? 0 : RANGES;
  const all = Math.max(1, now.ranges ?? RANGES);
  return Math.max(1, Math.min(RANGES, Math.round((now.range / all) * RANGES)));
}

/** Which parts show: the range, the radio, the call, or only the word that the microphone is off next to another HUD */
export function partsOf(plate, now) {
  if (!now.shown) return { range: false, radio: "", call: false };
  if (now.hud) return { range: Boolean(plate.withHud && now.muted), radio: "", call: false };
  return {
    range: Boolean(plate.range || now.muted),
    radio: plate.radio && now.radio > 0 ? now.radioText || String(now.radio) : "",
    call: Boolean(plate.call && now.call > 0),
  };
}

export function placeOf(plate, now) {
  const at = now.hud && plate.withHud ? plate.withHud : plate;
  const number = (value, usual) => (Number.isFinite(value) ? value : usual);
  const side = plate.side === "left" ? "left" : "right";
  const edge = plate.edge === "top" ? "top" : "bottom";
  return `${side}: calc(${number(at.x, 30)} * var(--p)); ${edge}: calc(${number(at.y, 30)} * var(--p)); --plate-scale: ${number(plate.scale, 1)}`;
}
