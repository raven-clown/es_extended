import { next } from "./plate.js";

export const garden = $state({ setup: null, items: [] });

export function take(message) {
  if (message.action === "keys") {
    if (garden.setup) garden.setup.keys = message.keys;
  } else if (message.action === "plate" || message.action === "at") {
    garden.items = next(garden.items, message);
  }
}

export function over(key) {
  garden.items = garden.items.filter((item) => item.key !== key || !item.leaving);
}
