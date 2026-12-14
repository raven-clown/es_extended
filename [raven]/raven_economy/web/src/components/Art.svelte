<script>
  import Picture from "./Picture.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { entryLabel, accountIcon, toneOf } from "../lib/offers.js";

  let { e } = $props();

  const label = $derived(entryLabel(e, ui.view, ui.accounts));
  const srcs = $derived.by(() => {
    if (e.t !== "item" || !ui.images) return [];
    const list = [`${ui.images}/${e.name}.png`];
    if (e.name !== e.name.toLowerCase()) list.push(`${ui.images}/${e.name.toLowerCase()}.png`);
    return list;
  });
</script>

<span class="art tone-{toneOf(e)}">
  <Picture {srcs} {label} glyph={e.t === "item" ? null : accountIcon(e.name, ui.accounts)} />
</span>

<style>
  .art {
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
