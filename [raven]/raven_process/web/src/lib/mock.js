// Plays the game for the dev server: ?s=work, hand, batch, chain, oven, with &long=1, &many=1, &poor=1 and &pics=<path of item pictures>
import raw from "@locale?raw";

const ask = new URLSearchParams(location.search);
const send = (action, data = {}) => window.postMessage({ ...data, action }, "*");

const texts = Object.fromEntries([...raw.matchAll(/^\s*(\w+) = "(.*)",/gm)].map((m) => [m[1], m[2]]));
const long = ask.has("long");
const item = (name, label, count, more) => ({ name, label: long ? `${label} of the very first quality` : label, count, ...more });

const keys = { use: "E", stop: "X" };
const takes = [item("stone", "Stone", 1)];
const gives = [item("copper", "Copper", 1), item("gold", "Gold bar", 1, { open: true }), item("work_diamond", "Diamond", 1, { open: true })];
if (ask.has("many")) {
  takes.push(item("iron", "Raw iron", 4), item("coal", "Coal", 2), item("a", "Sand", 2), item("b", "Clay", 2));
  gives.push(item("steel", "Steel", 1), item("c", "Slag", 3));
}
const held = takes.map((_, i) => (ask.has("poor") ? 0 : 38 * (i * 400 + 1)));

const scenes = {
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
    const recipe = (index, label, a, b) => ({ index, label, takes: a, gives: b, duration: 3000, most: 100, fuel: { name: "coal", label: "Coal", count: 1 } });
    const recipes = [recipe(1, "Steel", [item("iron", "Raw iron", 1)], [item("steel", "Steel", 1)])];
    if (ask.has("many")) recipes.push(recipe(2, "Bronze", takes, gives));
    const many = ask.has("many");
    const rows = [[1, 1, 50, 0, 3000, 93], [2, 1, 100, 0, 3000, 4620]];
    if (many) rows.push([4, 2, 30, 4, 3000, 60], [5, 0, 30, 0, 3000, 60]);
    const bag = recipes.map((r) => ({ takes: r.takes.map(() => (ask.has("poor") ? 0 : 184)), gives: r.gives.map(() => 26), can: ask.has("poor") ? 0 : 100, fuel: 12 }));
    let now = ask.has("none") ? [] : rows;
    send("oven", { label: long ? "The steel mill at the end of the old harbour road by the river" : "Steel mill", slots: many ? 6 : 3, recipes, own: recipes.map((r) => r.index), chosen: 1, rows: now, bag });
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
