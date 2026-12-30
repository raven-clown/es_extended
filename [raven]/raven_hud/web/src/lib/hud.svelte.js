import { play } from "./sound.js";

const GROUPS = ["view", "me", "voice", "duty", "car", "panel"];

// Everything the game told so far. It only sends what changed
export const hud = $state({ setup: null, view: {}, me: {}, voice: {}, duty: {}, car: {}, panel: {} });

export function take(message) {
  if (message.action === "set") {
    for (const group of GROUPS) if (message[group]) Object.assign(hud[group], message[group]);
  } else if (message.action === "sound") play(message.name, hud.setup?.volume);
}
