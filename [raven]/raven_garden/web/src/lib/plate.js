const fill = (text, ...values) => values.reduce((out, value) => out.replace("%s", value), String(text ?? ""));

export function time(minutes, texts) {
  if (minutes < 1) return texts.under;
  if (minutes < 60) return fill(texts.minutes, minutes);
  return fill(texts.hours, Math.floor(minutes / 60), minutes % 60);
}

// The line that says how it stands
export function state(plate, texts) {
  if (plate.ready) return { text: texts.grown, kind: "good" };
  if (plate.dry) return { text: texts.stands, kind: "bad" };
  return { text: time(plate.left, texts), kind: "time" };
}

// The keys below the plate. One without a key only says what is missing
export function keys(plate, setup) {
  const { texts, keys: names } = setup;
  if (plate.work) return [{ key: names.stop, text: texts.do_stop }];
  const out = [];
  if (plate.text) out.push({ key: plate.use ? names.use : null, text: texts[plate.text] });
  if (plate.feed) out.push({ key: names.feed, text: texts.do_feed });
  return out;
}

// What makes a plate another size. The old one fades into the new one then, so nothing jumps
const shape = (plate) => [plate.id, Boolean(plate.work), Boolean(plate.ready), Boolean(plate.dry), plate.food].join();

// The plates on the screen: the one that is shown last, and the ones that are on their way out where they were
export function next(items, message) {
  if (message.action === "at") {
    return items.map((item) => (item.leaving && !item.swap ? item : { ...item, x: message.x, y: message.y }));
  }
  const now = items.find((item) => !item.leaving);
  const { plate, x, y } = message;
  if (plate && now && shape(now.plate) === shape(plate)) return items.map((item) => (item === now ? { ...item, plate, x, y } : item));
  const swap = Boolean(plate && now && now.plate.id === plate.id);
  const out = items.map((item) => (item.leaving ? { ...item, swap: false } : { ...item, leaving: true, swap }));
  if (plate) out.push({ key: Math.max(0, ...items.map((item) => item.key)) + 1, plate, x, y, leaving: false, swap });
  return out;
}
