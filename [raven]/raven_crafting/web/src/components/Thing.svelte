<script>
  import Picture from "./Picture.svelte";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { ui } from "../lib/state.svelte.js";
  import { labelOf, picturesOf, recipePictures } from "../lib/rules.js";
  import { barOf } from "../lib/uses.js";

  let { thing, recipe = null, eager = false, price = false } = $props();

  const srcs = $derived(recipe ? recipePictures(recipe, ui.images, held.pieces) : picturesOf(thing, ui.images, held.pieces));
  const piece = $derived(thing.kind === "item" ? barOf(held.pieces, thing.name, price) : null);
</script>

<Picture {eager} {srcs} label={labelOf(thing, ui.names)} glyph={thing.kind === "account" ? (ui.icons[thing.name] ?? "cash") : thing.kind === "custom" ? (ui.customs[thing.name]?.icon ?? "star") : null}>
  {#if piece}<UsesBar {piece} over />{/if}
</Picture>
