// What the pages for charges, prisoners and records work out by themselves. The server does all of it again
import { fill } from "./format.js";

// An empty list of the game arrives as an object
export const listOf = (value) => (Array.isArray(value) ? value : []);

export const money = (value, L) => fill(L.money, { n: Math.round(Number(value) || 0).toLocaleString("en-US") });

// Charges are numbers of the config, or the code of one that is gone
export const named = (charge, charges) => (typeof charge === "number" ? charges[charge - 1]?.label : charge) ?? "";

// The first charge, and how many more there are
export function brief(list, charges, L) {
  const [first, ...rest] = listOf(list);
  if (first === undefined) return "";
  const name = named(first, charges);
  return rest.length ? `${name} ${fill(L.and_more, { n: rest.length })}` : name;
}

export const placed = (place, prisons) => (typeof place === "number" ? prisons[place - 1]?.label : place) ?? "";

const total = (charges, picked, name) => picked.reduce((sum, index) => sum + (charges[index - 1]?.[name] ?? 0), 0);

const between = (sum, change, cap) => ({ least: Math.min(cap, Math.ceil((sum * change.least) / 100)), most: Math.min(cap, Math.floor((sum * change.most) / 100)) });

// The sentence before anybody changed it, and how far it can be changed
export function sentence(config, picked) {
  const fine = total(config.charges, picked, "fine");
  const minutes = total(config.charges, picked, "minutes");
  return {
    fine: Math.min(config.charge.fine, fine),
    minutes: Math.min(config.jail.most, minutes),
    fines: between(fine, config.charge.change, config.charge.fine),
    times: between(minutes, config.charge.change, config.jail.most),
  };
}

// The minutes somebody is really sent away for
export const term = (minutes, jail) => (minutes > 0 ? Math.max(jail.least, Math.min(jail.most, minutes)) : 0);

export const clamp = (value, { least, most }) => Math.max(least, Math.min(most, Math.round(Number(value) || 0)));

// The places somebody can be sent to for so long, with their number
export const places = (prisons, minutes) => prisons.map((place, i) => ({ ...place, index: i + 1, fits: !place.most || minutes <= place.most })).filter((place) => place.enable);

// Charges of the config by group, stars first. Typing looks through all of them
export function choices(charges, { group, text, stars }) {
  const wanted = text.trim().toLowerCase();
  return charges
    .map((charge, i) => ({ ...charge, index: i + 1 }))
    .filter((charge) => !charge.off && (wanted ? charge.label.toLowerCase().includes(wanted) : group === 0 ? stars[charge.index] : charge.group === group));
}

// Seconds a prisoner still has. Whoever is away waits, unless the time goes on without them
export const left = (row, passed, run) => (row.id || run ? Math.max(0, row.left - passed) : row.left);

// What happened to the money of a record: paid, cash, part, owed, cancelled, broke, or null without a fine
export function bill(row) {
  if (!row.fine) return null;
  if (row.owed) return row.paid ? "part" : "owed";
  if (row.paid) return row.bill ? "paid" : "cash";
  return row.bill ? "cancelled" : "broke";
}

export function remains(till, now, L) {
  if (!till) return L.endless;
  const hours = Math.max(1, Math.ceil((till - now) / 3600));
  if (hours < 24) return hours === 1 ? L.hour_left : fill(L.hours_left, { n: hours });
  const days = Math.round(hours / 24);
  return days === 1 ? L.day_left : fill(L.days_left, { n: days });
}
