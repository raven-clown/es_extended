// Plays the game for the dev server: ?s=offer, offerchain, work, hand, batch, chain, oven, with &long=1, &many=1, &poor=1 and &pics=<path of item pictures>
import raw from "@locale?raw";

const ask = new URLSearchParams(location.search);
const send = (action, data = {}) => window.postMessage({ ...data, action }, "*");

const texts = Object.fromEntries([...raw.matchAll(/^\s*(\w+) = "(.*)",/gm)].map((m) => [m[1], m[2]]));
const long = ask.has("long");
const item = (name, label, count, more) => ({ name, label: long ? `${label} of the very first quality` : label, count, ...more });

const keys = { use: "E", stop: "X", before: "UP", after: "DOWN", less: "LEFT", more: "RIGHT" };
const takes = [item("stone", "Stone", 1)];
const gives = [item("copper", "Copper", 1), item("gold", "Gold bar", 1, { open: true, maybe: true, chance: 10 }), item("work_diamond", "Diamond", 1, { open: true, maybe: true, chance: 2.5 })];
if (ask.has("many")) {
  takes.push(item("iron", "Raw iron", 4), item("coal", "Coal", 2), item("a", "Sand", 2), item("b", "Clay", 2));
  gives.push(item("steel", "Steel", 1), item("c", "Slag", 3));
}
const held = takes.map((_, i) => (ask.has("poor") ? 0 : 38 * (i * 400 + 1)));

const poor = ask.has("poor");
// What can be made at one place: every product with its rates
const made = [
  { label: "Iron bar", takes: ["iron", "Raw iron"], gives: [["steel", "Iron bar"]], rates: [["3 to 1", 3, 1, null, 3000], ["25 to 9-11", 25, 9, 11, 15000]] },
  { label: "Glass", takes: ["sand", "Sand"], gives: [["glass", "Glass"]], rates: [["5 to 1", 5, 1, null, 4000]] },
  { label: "Scrap", takes: ["stone", "Scrap"], gives: [["copper", "Copper", 60], ["iron", "Raw iron", 30], ["gold", "Gold bar", 10]], rates: [["5 to 1", 5, 1, null, 2000]] },
];
const pick = { product: 0, rate: 0 };
function offer(way = "steady", stations) {
  const { label, takes: [name, title], gives: outs, rates } = made[pick.product];
  const [, count, least, most, duration] = rates[pick.rate];
  const bag = poor ? 2 : 80;
  const can = Math.floor(bag / count);
  const need = [item(name, title, count)];
  const labels = rates.map((rate) => rate[0]);
  if (ask.has("many")) while (labels.length < 7) labels.push(`${labels.length * 50} to ${labels.length * 20}`);
  send("offer", {
    way, stations, label: long ? `${label} of the very first quality` : label, takes: need, held: [bag], can, duration: stations ? 15000 : duration, keys, lacks: can ? undefined : need,
    gives: outs.map(([id, text, chance]) => item(id, text, least, { most: most ?? undefined, maybe: chance ? true : undefined, chance })), rates: labels.length > 1 ? labels : undefined, rate: pick.rate + 1, others: true,
  });
}

const scenes = {
  offer: () => {
    pick.product = Number(ask.get("p")) || 0;
    offer();
    window.addEventListener("keydown", ({ key }) => {
      const way = { ArrowUp: -1, ArrowLeft: -1, ArrowDown: 1, ArrowRight: 1 }[key];
      if (key === "e") return send("work", { way: "steady", takes: [item("iron", "Raw iron", 3)], gives: [item("steel", "Iron bar", 1)], rounds: 26, done: 0, duration: 3000, made: [], held: [80], can: 26, keys });
      if (!way) return offer();
      if (key === "ArrowUp" || key === "ArrowDown") Object.assign(pick, { product: (pick.product + way + 3) % 3, rate: 0 });
      else pick.rate = (pick.rate + way + made[pick.product].rates.length) % made[pick.product].rates.length;
      offer();
    });
  },
  offerchain: () => offer("chain", [["Wash", "water"], ["Smelt", "flame"], ["Cast", "mould"]].map(([label, icon]) => ({ label, icon }))),
  work: () => {
    send("work", { way: "steady", takes, gives, rounds: 50, done: 12, duration: 4000, made: [12, 3, 1, 9, 27], held, can: 38, keys });
    let done = 12;
    if (ask.has("run")) setInterval(() => send("round", { done: ++done, duration: 4000, made: [done, 3, 1, 9, 27], lucky: done % 3 === 0 }), 4000);
  },
  hand: () => {
    send("work", { way: "hand", takes, gives: gives.slice(0, 1), rounds: 1, done: 3, duration: 3000, made: [6], held, can: 12, keys });
    setTimeout(() => {
      send("round", { done: 4, duration: 0, made: [8] });
      send("ended", { done: 4, made: [8] });
    }, 1500);
  },
  batch: () => send("work", { way: "batch", takes, gives, rounds: 20, done: 7, duration: 3000, made: [], held, can: 38, keys }),
  chain: () => {
    const stations = [["Wash", "water"], ["Smelt", "flame"], ["Cast", "mould"], ["Cut", "cut"], ["Pack", "pack"]].slice(0, ask.has("many") ? 5 : 3);
    send("work", {
      way: "chain", takes, gives: [item("gold", "Gold bar", 1), item("steel", "Steel", 1), item("c", "Slag", 2)].slice(0, ask.has("many") ? 3 : 1), rounds: 5, done: 0, duration: 5000, made: [], held, can: 5, keys,
      stations: stations.map(([label, icon]) => ({ label: long ? `${label} everything twice` : label, icon })),
    });
    send("station", { index: 1, stars: 3 });
    if (!ask.has("wait")) setTimeout(() => send("next", { index: 2, duration: 5000 }), 100);
  },
  oven: () => {
    const recipe = (index, product, label, rate, a, b) => ({ index, product, label, rate, takes: a, gives: b, most: 100, fuel: { name: "coal", label: "Coal", count: 1 } });
    const recipes = [recipe(1, 1, "Steel", "3 to 1", [item("iron", "Raw iron", 3)], [item("steel", "Steel", 1)]), recipe(2, 1, "Steel", "25 to 9-11", [item("iron", "Raw iron", 25)], [item("steel", "Steel", 9, { most: 11 })])];
    if (ask.has("one")) recipes.pop();
    if (ask.has("many")) recipes.push(recipe(3, 2, "Bronze", "1 to 1", takes, gives));
    const many = ask.has("many");
    const rows = [[1, 1, 50, 0, 3000, 93], [2, 1, 100, 0, 3000, 4620]];
    if (many) rows.push([4, 3, 30, 4, 3000, 60], [5, 0, 30, 0, 3000, 60]);
    const bag = recipes.map((r) => ({ takes: r.takes.map(() => (ask.has("poor") ? 0 : 184)), gives: r.gives.map(() => 26), can: ask.has("poor") ? 0 : 100, fuel: 12, time: 3000 }));
    const guest = ask.has("guest");
    let now = ask.has("none") ? [] : rows;
    send("oven", { label: long ? "The steel mill at the end of the old harbour road by the river" : "Steel mill", slots: many ? 6 : 3, recipes, own: guest ? [] : recipes.map((r) => r.index), chosen: guest ? 0 : 1, rows: now, bag: guest ? [] : bag });
    window.addEventListener("posted", ({ detail: { name, body } }) => {
      if (name === "close") return send("ovenClose");
      if (name === "choose") return;
      setTimeout(() => {
        now = now.filter((row) => row[0] !== body.slot);
        if (name === "fill") now.push([body.slot, body.recipe, 100, 0, 3000, 0]);
        send("ovenRows", { rows: now });
        send("ovenAnswered", { slot: body.slot });
      }, 250);
    });
  },
};

export function play() {
  send("setup", { texts, images: ask.get("pics") ?? "", scale: Number(ask.get("scale")) || 1, stop: true });
  scenes[ask.get("s")]?.();
  window.addEventListener("message", ({ data }) => data?.scene && scenes[data.scene]());
}
