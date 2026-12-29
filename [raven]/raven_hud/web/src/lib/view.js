// What a value looks like. The game only sends numbers

export const DANGER = "rgb(var(--red-rgb))";
export const WARNING = "rgb(var(--warn-rgb))";

export function toneOf(value, limits, usual = "#ffffff") {
  if (value < limits.critical) return DANGER;
  return value < limits.low ? WARNING : usual;
}

export function tyreTone(value, limits) {
  if (value <= 0) return DANGER;
  return value < limits.tyres ? WARNING : "#dfe8f5";
}

export const flats = (tyres) => (tyres || []).flatMap((value, i) => (value <= 0 ? [i] : []));

export function flatText(tyres, texts) {
  const list = flats(tyres);
  if (!list.length) return "";
  if (list.length > 1) return texts.flat_many.replace("%s", list.length);
  if (tyres.length === 2) return list[0] ? texts.flat_rear : texts.flat_front;
  return texts[`flat_${list[0] + 1}`];
}

const letter = (gear) => (gear === -1 ? "R" : gear === 0 ? "N" : gear);

// The gear before, this one and the next
export function gears(gear, count) {
  if (gear === false || gear === undefined) return ["", "", ""];
  return [gear > -1 ? letter(gear - 1) : "", letter(gear), gear < Math.max(count || 0, gear) ? letter(gear + 1) : ""];
}

const BELT = ["", "", "bad slow", "good"];

// The signs above and below the speed. A flat tyre takes the place of a belt that has nothing to say
export function signs(car, features) {
  const above = [];
  const below = [];
  const flat = flats(car.tyres).length > 0;
  const wheels = car.kind === "car" || car.kind === "bike";
  if (features.lamps) {
    if (car.kind === "car") above.push({ sign: "high", how: car.lamp === 2 ? "on" : "" });
    above.push({ sign: "lamp", how: car.lamp ? "good" : "" });
  }
  if (flat) above.push({ sign: "tyre", how: "bad" });
  if (car.belt && !(flat && car.belt === 1)) above.push({ sign: "belt", how: BELT[car.belt] });
  if (features.handbrake && wheels && (car.kind === "car" || car.hand)) below.push({ sign: "brake", how: car.hand ? (car.speed > 0 ? "bad" : "on") : "" });
  if (features.lock && wheels) (car.kind === "car" ? below : above).push({ sign: "lock", how: car.lock ? "on" : "" });
  return { above, below };
}

// In the middle layout lights stand on the left side, the rest on the right
export function sides(car, features) {
  const { above, below } = signs(car, features);
  const all = [...above, ...below];
  const light = ({ sign }) => sign === "high" || sign === "lamp";
  return { left: all.filter(light), right: all.filter((one) => !light(one)) };
}

export const has = (mask, index) => Math.floor((mask || 0) / 2 ** index) % 2 === 1;

const WINDS = ["north", "east", "south", "west"];

export const winds = (texts) => WINDS.map((name, i) => ({ text: texts[name], angle: i * 90 }));

export const wind = (heading, texts) => texts[WINDS[Math.round((heading || 0) / 90) % 4]];

// Seats in rows of two, as they are in most vehicles, and of four in a bus. index is the one of the game, the driver is -1
export function seatRows(seats) {
  const list = seats || [];
  const [across, size, x, step] = list.length > 8 ? [4, 32, [160, 196, 236, 272], 42] : list.length > 4 ? [2, 36, [186, 242], 46] : [2, 40, [184, 240], 68];
  return list.map((state, i) => ({ state, index: i - 1, size, x: x[i % across], down: Math.floor(i / across) * step }));
}
