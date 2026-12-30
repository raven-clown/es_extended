import locale from "@locale?raw";

const texts = Object.fromEntries([...locale.matchAll(/^\s*(\w+) = "((?:[^"\\]|\\.)*)"/gm)].map((found) => [found[1], found[2]]));

const setup = {
  texts,
  kinds: ["Cabbage", "Corn", "Pumpkin", "Night blooming moonflower"],
  foods: ["Fertiliser", "Fast fertiliser", "Rich fertiliser"],
  places: ["Well"],
  look: { scale: 1, colors: {}, show: { water: true, fertiliser: true, time: true } },
  keys: { use: "E", feed: "G", stop: "X" },
};

const one = { id: 1, kind: 2, food: 2, percent: 62, ready: false, dry: false, water: 71, left: 27, other: false, use: false, feed: false };
export const PLATES = {
  grows: one,
  thirsty: { ...one, id: 2, kind: 1, food: 0, percent: 38, water: 22, left: 74, use: true, text: "do_water", feed: true },
  dry: { ...one, id: 3, kind: 3, food: 0, percent: 45, water: 0, dry: true, left: -1, use: true, text: "do_water" },
  ready: { ...one, id: 4, kind: 3, food: 3, percent: 100, ready: true, water: 40, left: 0, use: true, text: "do_harvest" },
  other: { ...one, id: 5, kind: 4, food: 0, percent: 9, water: 0, dry: true, left: -1, other: true, use: false, text: "can_empty" },
  work: { id: 2, work: "work_water", duration: 3500 },
  place: { id: -1, place: 1, use: true, text: "do_refill" },
};

const SPOTS = { grows: [0.2, 0.42], thirsty: [0.42, 0.42], dry: [0.64, 0.42], ready: [0.86, 0.42], other: [0.25, 0.78], work: [0.5, 0.78], place: [0.72, 0.78] };

// ?all shows every state at once, ?plate=dry one of them. window.say(message) stands in for the game
export function show(begin, take, all) {
  const query = new URLSearchParams(location.search);
  const kinds = query.get("labels");
  begin({ ...setup, kinds: kinds ? kinds.split(",") : setup.kinds, look: { ...setup.look, scale: Number(query.get("scale") || 1) } });
  window.say = take;
  window.PLATES = PLATES;
  const ready = (name) => ({ ...PLATES[name], ...(PLATES[name].work ? { work: texts[PLATES[name].work] } : {}) });
  if (query.has("all")) {
    all(Object.keys(PLATES).map((name, i) => ({ key: i + 1, plate: ready(name), x: SPOTS[name][0], y: SPOTS[name][1], leaving: false })));
  } else {
    take({ action: "plate", plate: ready(query.get("plate") || "thirsty"), x: 0.5, y: 0.55 });
  }
}
