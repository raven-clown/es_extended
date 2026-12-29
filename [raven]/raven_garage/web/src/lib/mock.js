import { ART } from "./art.js";

export const mockLocale = {
  second: { garage: "", pound: "" },
  empty: "NO VEHICLES",
  search: "Search plate or name",
  no_match: 'No match for "%s"',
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
  expires: "EXPIRES",
  rented_out: "RENTED OUT UNTIL",
  rented: "RENTED UNTIL",
  rented_to: "RENTED TO %s",
  rented_from: "RENTED FROM %s",
  rent_out: "RENT OUT",
  rent_title: "RENT OUT %s",
  rent_target: "PLAYER ID",
  rent_hours: "HOURS",
  rent_price: "PRICE",
  rent_fee: "FEE",
  rent_get: "YOU GET",
  rent_send: "SEND OFFER",
  rent_offer: "RENTAL OFFER",
  rent_from: "FROM %s",
  rent_until: "UNTIL",
  accept: "ACCEPT",
  decline: "DECLINE",
  cancel: "CANCEL",
  expired: "EXPIRED",
  expired_hint: "EMPTY THE TRUNK TO REMOVE",
  days: "%dd %dh",
  hours: "%dh %dm",
  minutes: "%dm",
  under_minute: "<1m",
  time_left: "%s left",
  mine: "MINE",
  with: "WITH %s",
  lent_by: "LENT BY %s",
  no_right: "NOT FOR YOUR RANK",
  away: "NOT AVAILABLE RIGHT NOW",
};

const NOW = Math.floor(Date.now() / 1000);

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
  { plate: "EVT 120", model: 9, display: "SHABUPIGUP", label: "Event Car", role: "owner", expires: NOW + 5 * 3600, state: "here", garage: "main", parking: "Legion garage", fuel: 100, engine: 100, body: 100, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 0, capacity: 40 } },
  { plate: "EVT 121", model: 10, display: "COMET2", label: "Comet", role: "owner", expires: NOW - 60, shell: true, state: "here", garage: "main", parking: "Legion garage", fuel: 70, engine: 90, body: 90, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 6, capacity: 40 } },
  { plate: "RNT 300", model: 11, display: "ZENTORNO", label: "Zentorno", role: "renter", rentUntil: NOW + 3 * 86400, other: "Prasert Wongsa", state: "here", garage: "main", parking: "Legion garage", fuel: 80, engine: 100, body: 95, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 3, capacity: 30 } },
  { plate: "RVN 812", model: 12, display: "ADDER", label: "Adder", role: "owner", rentUntil: NOW + 20 * 3600, other: "Malee Srisuk", state: "out", fuel: 60, engine: 100, body: 100, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 0, capacity: 30 } },
];

const together = [
  { plate: "HWK 001", model: 13, display: "GRANGER", label: "Granger", role: "group", group: "HWK", state: "here", garage: "main", parking: "Legion garage", fuel: 92, engine: 100, body: 100, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 0, capacity: 200 } },
  { plate: "HWK 014", model: 14, display: "SULTAN", label: "Sultan", role: "group", group: "HWK", lent: "Malee Srisuk", state: "here", garage: "main", parking: "Legion garage", fuel: 51, engine: 90, body: 84, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 0, capacity: 50 } },
  { plate: "HWK 022", model: 15, display: "BALLER", label: "Baller", role: "group", group: "HWK", no: "right", state: "here", garage: "main", parking: "Legion garage", fuel: 100, engine: 100, body: 100, tyres: four("ok", "ok", "ok", "ok"), trunk: { used: 0, capacity: 120 } },
  { plate: "HWK 031", model: 16, display: "SPEEDO", label: "Speedo", role: "group", group: "HWK", with: "Prasert Wongsa", no: "held", state: "out", fuel: 66, engine: 95, body: 71, tyres: four("ok", "ok", "ok", "ok") },
];

export const mockOffer = {
  id: 1,
  plate: "RVN 509",
  display: "RIATA",
  label: "Riata",
  name: "Weekend truck",
  hours: 24,
  price: 25000,
  now: NOW,
  untilUnix: NOW + 24 * 3600,
  from: "John Doe",
  timeout: 30,
};

function kindVehicles() {
  const base = vehicles.find((v) => v.plate === "RVN 001");
  return Object.keys(ART).map((kind, i) => ({
    ...base,
    plate: `KND ${String(i + 1).padStart(3, "0")}`,
    model: 100 + i,
    display: kind.toUpperCase(),
    label: kind,
    name: undefined,
    vkind: kind,
  }));
}

export function mockOpen() {
  const params = new URLSearchParams(location.search);
  const pound = params.has("pound");
  const list = params.has("kinds") ? kindVehicles() : params.has("alone") ? vehicles : [...vehicles, ...together];
  return {
    action: "open",
    delay: params.has("fast") ? 0 : 3000,
    favorites: ["RVN 509"],
    images: { path: params.get("img") ?? "img/vehicles/", ext: ".png" },
    locale: mockLocale,
    meta: { now: NOW, warn: 86400, rent: { enabled: true, maxHours: 168, maxPrice: 10000000, fee: 15000, feePercent: 0 } },
    data: pound
      ? {
          kind: "pound",
          title: "Impound lot",
          vehicles: list,
          options: { retrieve: 3000, retrieve_repair: 1000, send: [{ name: "main", label: "Legion garage", fee: 1500 }] },
        }
      : {
          kind: "garage",
          title: "Legion garage",
          vehicles: list,
          options: { spawn: 0, refuel: 200, repair: 500, trunk: 0, rename: 0, transfer: 1000, rent: 0 },
        },
  };
}
