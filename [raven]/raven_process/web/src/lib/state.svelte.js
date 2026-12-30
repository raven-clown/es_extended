// What the game sent. Data stays after something closed, so it can glide away with its content
export const ui = $state({
  texts: {},
  images: "",
  stop: true,
  work: null,
  shown: false,
  oven: null,
  open: false,
  busy: {},
});

const BUSY = 6000;

const rowsOf = (rows) => {
  const now = performance.now();
  return (Array.isArray(rows) ? rows : []).map(([slot, recipe, rounds, taken, duration, passed]) => [slot, recipe, rounds, taken, duration, now - passed * 1000]);
};
// An empty Lua table arrives as an object
const listOf = (value) => (Array.isArray(value) ? value : []);

const on = {
  setup({ texts, images, scale, stop }) {
    ui.texts = texts;
    ui.images = images;
    ui.stop = stop !== false;
    if (Number(scale) > 0) document.documentElement.style.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, Number(scale)))));
  },
  work(data) {
    ui.work = { ...data, stations: listOf(data.stations), made: listOf(data.made), held: listOf(data.held), station: 1, stars: [], running: true, over: false, beat: 0, lucky: 0 };
    ui.shown = true;
  },
  offer(data) {
    ui.work = {
      ...data, offer: true, stations: listOf(data.stations), held: listOf(data.held), rates: listOf(data.rates), lacks: listOf(data.lacks),
      made: [], rounds: data.can, done: 0, station: 0, stars: [], running: false, over: false, beat: 0, lucky: 0,
    };
    ui.shown = true;
  },
  round({ done, duration, made, lucky }) {
    if (!ui.work) return;
    Object.assign(ui.work, { done, made: listOf(made), running: duration > 0, beat: ui.work.beat + 1 });
    if (duration > 0) ui.work.duration = duration;
    if (lucky) ui.work.lucky += 1;
  },
  station({ index, stars }) {
    if (!ui.work) return;
    ui.work.stars[index - 1] = stars;
    Object.assign(ui.work, { running: false, waiting: index < ui.work.stations.length });
  },
  next({ index, duration }) {
    if (ui.work) Object.assign(ui.work, { station: index, duration, running: true, waiting: false, beat: ui.work.beat + 1 });
  },
  bag({ held, can }) {
    if (ui.work) Object.assign(ui.work, { held: listOf(held), can });
  },
  ended({ done, made }) {
    if (ui.work) Object.assign(ui.work, { done, made: listOf(made), running: false, waiting: false, over: true });
  },
  hide() {
    ui.shown = false;
  },
  oven(data) {
    ui.oven = { ...data, rows: rowsOf(data.rows), own: listOf(data.own) };
    ui.busy = {};
    ui.open = true;
  },
  ovenRows({ rows }) {
    if (ui.oven) ui.oven.rows = rowsOf(rows);
  },
  ovenBag({ bag }) {
    if (ui.oven) ui.oven.bag = bag;
  },
  ovenAnswered({ slot }) {
    ui.busy[slot] = false;
  },
  ovenClose() {
    ui.open = false;
  },
};

export function listen() {
  const hear = (event) => {
    const act = event.data && on[event.data.action];
    if (act) act(event.data);
  };
  window.addEventListener("message", hear);
  return () => window.removeEventListener("message", hear);
}

const waits = {};

export function wait(slot) {
  ui.busy[slot] = true;
  clearTimeout(waits[slot]);
  waits[slot] = setTimeout(() => (ui.busy[slot] = false), BUSY);
}
