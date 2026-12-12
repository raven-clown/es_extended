export const mockLocale = {
  search: "Search plate or name",
  empty: "No vehicles",
  plate: "Plate",
  garage: "Garage",
  here: "In this garage",
  elsewhere: "In %s",
  out: "Out",
  impounded: "Impounded",
  spawn: "Take out",
  repair: "Repair",
  refuel: "Refuel",
  trunk: "Trunk",
  rename: "Rename",
  retrieve: "Retrieve",
  save: "Save",
  cancel: "Cancel",
  free: "Free",
  fuel: "Fuel",
  engine: "Engine",
  body: "Body",
};

const vehicles = [
  { plate: "RVN 001", model: 1, display: "ELEGY", label: "Elegy RH8", name: "Night shift", state: "here", parking: "Legion garage", fuel: 86, engine: 100, body: 97 },
  { plate: "RVN 214", model: 2, display: "SULTAN2", label: "Sultan Classic", state: "elsewhere", parking: "Sandy garage", fuel: 42, engine: 74, body: 61 },
  { plate: "RVN 377", model: 3, display: "KURUMA", label: "Kuruma", state: "out", fuel: 18, engine: 55, body: 40 },
  { plate: "RVN 452", model: 4, display: "BUFFALO", label: "Buffalo", state: "impounded", fuel: 64, engine: 20, body: 12 },
  { plate: "RVN 509", model: 5, display: "RIATA", label: "Riata", state: "here", parking: "Legion garage", fuel: 100, engine: 100, body: 100 },
];

export function mockOpen() {
  const pound = new URLSearchParams(location.search).has("pound");
  return {
    action: "open",
    images: { path: "img/vehicles/", ext: ".png" },
    locale: mockLocale,
    data: pound
      ? { kind: "pound", title: "Impound lot", vehicles, options: { retrieve: 3000 } }
      : { kind: "garage", title: "Legion garage", vehicles, options: { spawn: 0, repair: 500, refuel: 200, trunk: 0, rename: 0, transfer: 1000 } },
  };
}
