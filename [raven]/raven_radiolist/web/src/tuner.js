// The number on the dial. Nothing here touches the page

export function createTuner(min, max) {
  let text = "";
  let shift = 0;

  const value = () => (text === "" ? null : Number(text));

  // The scale glides with the number, a long way is cut so it never races
  function move(before) {
    const now = value();
    if (now !== null && before !== null) shift += Math.max(-12, Math.min(12, now - before));
  }

  return {
    value,
    text: () => text,
    shift: () => shift,
    set(next) {
      const before = value();
      text = String(next);
      move(before);
    },
    // What is in the field after a key, only digits stay
    type(raw) {
      const before = value();
      text = String(raw).replace(/\D/g, "").slice(0, 6).replace(/^0+(?=\d)/, "");
      move(before);
      return text;
    },
    step(by) {
      const before = value();
      text = String(Math.max(min, Math.min(max, (before ?? min - Math.sign(by)) + by)));
      move(before);
    },
  };
}
