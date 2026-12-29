const ROOM = 40;

// Where a row of tabs has to be scrolled to so that one of them is seen whole, with a little of its neighbour
export function scrollFor(left, width, now, seen) {
  if (left - ROOM < now) return Math.max(0, left - ROOM);
  if (left + width + ROOM > now + seen) return left + width + ROOM - seen;
  return now;
}
