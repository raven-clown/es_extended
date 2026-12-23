import { ui } from "./state.svelte.js";
import { actionAllowed } from "./items.js";
import { PANES, moveRefusal } from "./moves.js";

export function accepts(drag, zone) {
  if (!drag || !zone) return false;
  if (zone === "slot") {
    if (drag.from === "slot" || drag.from === "key") return true;
    return drag.from === "primary" && !ui.secondary && actionAllowed(ui.config, "shortcut", drag.item);
  }
  if (!ui.secondary || drag.from === zone || !PANES.includes(drag.from) || !PANES.includes(zone)) return false;
  return !moveRefusal(ui.boxes, ui.bound, drag.item, drag.from, zone);
}

export function ready(zone) {
  return !!ui.drag && ui.drag.phase === "drag" && accepts(ui.drag, zone);
}

export function over(key) {
  return !!ui.over && ui.over === key && !!ui.drag && accepts(ui.drag, key.split(":")[0]);
}

export function zoneKey(el) {
  if (!el) return null;
  const zone = el.dataset.drop;
  return zone === "slot" ? `slot:${el.dataset.row}:${el.dataset.slot}` : zone;
}
