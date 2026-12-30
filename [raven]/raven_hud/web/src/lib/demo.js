import source from "@locale?raw";

// Only for the browser of a developer: ?s=<scene>, and window.hud(message) for what the game would send

const texts = Object.fromEntries([...source.slice(source.indexOf("ui = {")).matchAll(/(\w+) = "([^"]*)"/g)].map(([, key, text]) => [key, text]));

const setup = {
  texts,
  units: "kmh",
  volume: 0.5,
  features: {
    status: {},
    dials: { tyres: true, flat: true, doors: true, lamps: true, signals: true, handbrake: true, lock: true, fuel: true, engine: true },
    panel: { doors: true, hood: true, trunk: true, windows: true, seats: true, engine: true, hazard: true },
  },
  look: {
    scale: 1,
    emblem: "",
    status: { left: 30, bottom: 30, scale: 1 },
    chips: { right: 30, bottom: 30, scale: 1 },
    corner: { right: 30, bottom: 74, scale: 1 },
    middle: { bottom: 30, scale: 1 },
    panel: { scale: 1 },
    colors: { accent: "#0aaffb", danger: "#ff5d5d", warning: "#f5b545", good: "#7fe0a4" },
    limits: { health: 25, needs: 20, tyres: 45, low: 30, critical: 15, revs: 7 },
  },
};

const fine = { hp: 86, armour: 45, run: 82, id: 204, date: "29/12/2026", clock: "21:14", food: 72, water: 54, air: false };
const hurt = { ...fine, hp: 18, armour: 0, run: 34, food: 14, water: 38 };
const drive = { kind: "car", rpm: 5.3, speed: 128, gear: 4, gears: 6, top: 280, fuel: 64, body: 91, turn: 0, tyres: [100, 92, 100, 88], doors: 0, lamp: 2, belt: 1, hand: false, lock: false, brake: false };
const worn = { ...drive, rpm: 7.4, speed: 96, gear: 2, fuel: 11, body: 24, tyres: [100, 38, 71, 0], lamp: 1, hand: true, brake: true };
const parked = { ...drive, rpm: 0, speed: 0, gear: 0, doors: 17, tyres: [100, 92, 100, 0], lamp: 0, hand: true };
const inside = { plate: "RVN 509", name: "Riata", there: 63, usable: 15, driver: true, seats: [2, 1, 0, 0], windows: 0, hazard: true, engine: true, lock: false, doors: 17, tyres: [100, 92, 100, 0] };
const view = { shown: true, mode: "corner", car: true, map: true, panel: false };

const SCENES = {
  foot: { me: { ...fine, air: 61 }, view: { ...view, car: false, map: false } },
  car: { car: drive },
  corner: { me: hurt, car: { ...worn, doors: 1 }, voice: { range: 3 } },
  middle: { car: { ...drive, turn: 1 }, view: { ...view, mode: "middle" } },
  low: { me: hurt, car: worn, voice: { range: 3 }, view: { ...view, mode: "middle" } },
  panel: { car: parked, panel: inside, view: { ...view, panel: true } },
  passenger: { car: { ...parked, doors: 32 }, panel: { ...inside, driver: false, usable: 10, doors: 32, seats: [1, 2, 0, 0], hazard: false }, view: { ...view, mode: "middle", panel: true } },
  van: { car: parked, panel: { ...inside, there: 3, usable: 3, seats: [2, 0, 1, 0, 0, 1, 0, 0] }, view: { ...view, panel: true } },
  bus: { car: parked, panel: { ...inside, there: 3, usable: 3, seats: [2, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0] }, view: { ...view, panel: true } },
  bike: { car: { ...drive, kind: "bike", rpm: 3.1, speed: 64, gear: 3, fuel: 48, body: 100, tyres: [100, 40], lamp: 1, belt: 0 } },
  boat: { car: { ...drive, kind: "boat", rpm: 2.4, speed: 31, top: 160, gear: false, fuel: 82, body: 76, tyres: false, lamp: 1, belt: 0, heading: 38 } },
  plane: { car: { ...drive, kind: "plane", rpm: 6.2, speed: 214, top: 400, gear: false, fuel: 57, body: 88, tyres: false, lamp: 1, belt: 0, height: 1240 } },
  slow: { car: { kind: "slow", speed: 19 } },
};

export function show(begin, take) {
  const query = new URLSearchParams(location.search);
  const scene = SCENES[query.get("s")] || SCENES.car;
  begin({ ...setup, units: query.get("units") || "kmh" });
  const all = { view, me: fine, voice: { range: 2, name: "Normal" }, duty: { police: 12, medics: 4 }, ...scene };
  if (query.get("mode")) all.view = { ...all.view, mode: query.get("mode") };
  take({ action: "set", ...all });
  window.hud = take;
}
