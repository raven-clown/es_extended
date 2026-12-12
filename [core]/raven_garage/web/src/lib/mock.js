export const mockLocale = {
  empty: "NO VEHICLES",
  plate: "PLATE",
  model: "MODEL",
  name: "NAME",
  garage: "GARAGE",
  out: "OUT",
  impounded: "POUND",
  spawn: "SPAWN",
  refuel: "FUEL",
  repair: "REPAIR",
  trunk: "TRUNK",
  rename: "RENAME",
  retrieve: "POUND",
  retrieve_repair: "POUND + REPAIR",
  send: "SEND TO %s",
  rename_hint: "Enter to save, ESC to cancel",
  free: "FREE",
  wait: "PLEASE WAIT",
  fuel: "FUEL",
  engine: "ENGINE",
  body: "BODY",
  tyres: "TYRES",
  trunk_space: "TRUNK",
  trunk_left: "%s LEFT",
  trunk_full: "FULL",
  count: "%d VEHICLES",
  ready: "%d READY",
  favorites: "FAVORITES",
  all: "ALL",
  here: "IN GARAGE",
  elsewhere: "OTHER GARAGE",
  tyre_ok: "OK",
  tyre_leak: "LEAKING",
  tyre_flat: "FLAT",
  tyre_rim: "DESTROYED",
  pos_fl: "FL",
  pos_fr: "FR",
  pos_ml: "ML",
  pos_mr: "MR",
  pos_rl: "RL",
  pos_rr: "RR",
  pos_f: "F",
  pos_r: "R",
};

const four = (fl, fr, rl, rr) =>
  [
    ["fl", fl],
    ["fr", fr],
    ["rl", rl],
    ["rr", rr],
  ].map(([pos, s]) => ({ pos, state: s, health: s === "ok" ? 100 : s === "leak" ? 62 : s === "flat" ? 35 : 0 }));

const vehicles = [
  { plate: "RVN 001", model: 1, display: "ELEGY", label: "Elegy RH8", name: "Night shift", state: "here", garage: "main", parking: "Legion garage", fuel: 86, engine: 100, body: 97, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 4, capacity: 10 } },
  { plate: "RVN 214", model: 2, display: "SULTAN2", label: "Sultan Classic", state: "elsewhere", garage: "sandy", parking: "Sandy garage", fuel: 42, engine: 74, body: 61, tyres: four("ok", "leak", "ok", "ok"), trunk: { used: 10, capacity: 10 } },
  { plate: "RVN 377", model: 3, display: "KURUMA", label: "Kuruma", state: "out", fuel: 18, engine: 55, body: 40, tyres: four("flat", "ok", "ok", "leak"), trunk: { used: 0, capacity: 50 } },
  { plate: "RVN 452", model: 4, display: "BUFFALO", label: "Buffalo", state: "impounded", fuel: 64, engine: 20, body: 12, tyres: four("rim", "flat", "leak", "ok"), trunk: { used: 31, capacity: 50 } },
  { plate: "EVT 900", model: 6, display: "BMX", label: "BMX", state: "impounded", free: true, fuel: 100, engine: 100, body: 100, tyres: [{ pos: "f", state: "ok", health: 100 }, { pos: "r", state: "ok", health: 100 }] },
  { plate: "RVN 509", model: 5, display: "RIATA", label: "Riata", state: "here", garage: "main", parking: "Legion garage", fuel: 100, engine: 100, body: 100, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 120, capacity: 150 } },
  { plate: "RVN 610", model: 7, display: "SANDKING", label: "Sandking XL", state: "here", garage: "main", parking: "Legion garage", fuel: 55, engine: 88, body: 80, tyres: four("ok", "ok", "leak", "leak"), trunk: { used: 260, capacity: 500 } },
  { plate: "RVN 733", model: 8, display: "JESTER4", label: "Jester RR", state: "here", garage: "main", parking: "Legion garage", fuel: 9, engine: 35, body: 22, tyres: four("flat", "flat", "ok", "ok"), trunk: { used: 12, capacity: 60 } },
];

export function mockOpen() {
  const params = new URLSearchParams(location.search);
  const pound = params.has("pound");
  return {
    action: "open",
    delay: params.has("fast") ? 0 : 3000,
    favorites: ["RVN 509"],
    images: { path: "img/vehicles/", ext: ".png" },
    locale: mockLocale,
    data: pound
      ? {
          kind: "pound",
          title: "Impound lot",
          vehicles,
          options: { retrieve: 3000, retrieve_repair: 1000, send: [{ name: "main", label: "Legion garage", fee: 1500 }] },
        }
      : {
          kind: "garage",
          title: "Legion garage",
          vehicles,
          options: { spawn: 0, refuel: 200, repair: 500, trunk: 0, rename: 0, transfer: 1000 },
        },
  };
}
