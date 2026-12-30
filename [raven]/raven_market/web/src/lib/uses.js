// Items with a number of uses: every number left is an item name of its own, and the core says what each one looks like.
// The manifest loads "@raven_core/lib/itempieces.lua", which answers here

export const pieceOf = (pieces, name) => (name && pieces?.[name]) || null;

export const baseOf = (pieces, name) => pieceOf(pieces, name)?.base || name;

// What the bar of a picture shows. The main name is a new piece, but as a price any piece will do and there is no bar
export function barOf(pieces, name, price = false) {
  const piece = pieceOf(pieces, name);
  return piece && !(price && piece.base === name) ? piece : null;
}

// Names of pictures to try, the best one first
export const picturesOf = (pieces, name) => pieceOf(pieces, name)?.pictures || [name];

export function watchPieces(set) {
  if (typeof GetParentResourceName !== "function") return;
  const ask = () =>
    fetch(`https://${GetParentResourceName()}/itemPieces`, { method: "POST", body: "{}" })
      .then((answer) => answer.json())
      .then((pieces) => set(pieces || {}))
      .catch(() => {});
  window.addEventListener("message", (e) => e.data?.action === "itemPieces" && ask());
  ask();
}
