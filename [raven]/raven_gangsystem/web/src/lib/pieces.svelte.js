import { watchPieces } from "./uses.js";

class Held {
  pieces = $state.raw({});
}

// The items with a number of uses, for every part of the page that draws an item
export const held = new Held();

watchPieces((pieces) => (held.pieces = pieces));
