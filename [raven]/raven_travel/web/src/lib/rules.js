// Seconds until a card opens again. The server said how many there were at `since`
export const left = (state, since, now) => (state?.seconds > 0 ? Math.max(0, state.seconds - Math.floor((now - since) / 1000)) : 0);

export function hms(seconds) {
  const all = Math.max(0, Math.floor(seconds));
  const two = (n) => String(n).padStart(2, "0");
  const hours = Math.floor(all / 3600);
  return `${hours ? `${hours}:` : ""}${hours ? two(Math.floor(all / 60) % 60) : Math.floor(all / 60) % 60}:${two(all % 60)}`;
}

// The zones somebody sees something in, each with the cards they see
export function visible(zones, states) {
  return zones.map((zone) => ({ ...zone, list: zone.list.filter((card) => states.has(card.index)) })).filter((zone) => zone.list.length > 0);
}

// The lit card: the one that was pointed at, or the first one they can go to
export function litOf(cards, states, pointed) {
  if (cards.some((card) => card.index === pointed)) return pointed;
  return cards.find((card) => !states.get(card.index)?.why)?.index ?? 0;
}

export function pictureOf(image, images) {
  if (!image) return "";
  if (/[:/]/.test(image)) return image;
  const path = String(images?.path ?? "");
  if (!path) return "";
  return `${path}${path.endsWith("/") ? "" : "/"}${encodeURIComponent(image)}${images?.ext ?? ".webp"}`;
}
