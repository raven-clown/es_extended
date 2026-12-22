// A place to hit between 0 and 1, with a perfect part in its middle

export function createZone(note, random) {
  const size = note.zone / 100;
  const best = (size * (note.perfect || 0)) / 100;
  return {
    size,
    best,
    from: 0,
    // Between two edges, and not on top of where the marker is
    move(low, high, away = null) {
      const room = Math.max(0, high - size - low);
      let from = low + random() * room;
      for (let i = 0; away !== null && i < 8 && Math.abs(from + size / 2 - away) < size / 2 + 0.12; i += 1) from = low + random() * room;
      this.from = room > 0 ? from : Math.max(0, high - size);
    },
    has: (at, from) => at >= from && at <= from + size,
    perfect: (at, from) => best > 0 && Math.abs(at - from - size / 2) <= best / 2,
  };
}
