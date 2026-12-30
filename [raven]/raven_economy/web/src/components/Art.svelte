<script>
  import Picture from "./Picture.svelte";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { ui, t } from "../lib/state.svelte.js";
  import { entryLabel, iconOf, toneOf } from "../lib/offers.js";
  import { barOf, picturesOf } from "../lib/uses.js";

  let { e, price = false } = $props();

  const label = $derived(entryLabel(e, ui.view, ui.accounts, t("tickets")));
  const piece = $derived(e.t === "item" ? barOf(held.pieces, e.name, price) : null);
  const srcs = $derived.by(() => {
    if (e.t !== "item" || !ui.images) return [];
    return [...new Set(picturesOf(held.pieces, e.name).flatMap((name) => [name, name.toLowerCase()]))].map((name) => `${ui.images}/${name}.png`);
  });
</script>

<span class="art tone-{toneOf(e)}">
  <Picture {srcs} {label} glyph={iconOf(e, ui.accounts)} />
  {#if piece}<UsesBar {piece} over />{/if}
</span>

<style>
  .art {
    position: relative;
    display: block;
    width: 100%;
    height: 100%;
  }
  .tone-ok :global(.ph) {
    color: var(--ok);
  }
  .tone-warn :global(.ph) {
    color: var(--warn);
  }
  .tone-text :global(.ph) {
    color: var(--text-2);
  }
</style>
