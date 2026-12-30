<script>
  import Icon from "./Icon.svelte";
  import UsesBar from "./UsesBar.svelte";
  import { held } from "../lib/pieces.svelte.js";
  import { picturesOf, pieceOf } from "../lib/uses.js";

  let { base, name, label = "", kind = "item", size = 22 } = $props();
  let step = $state(0);
  let loaded = $state(false);

  const piece = $derived(kind === "item" ? pieceOf(held.pieces, name) : null);
  const sources = $derived(base && name ? [...new Set(picturesOf(piece ? held.pieces : null, name).flatMap((file) => [file, file.toLowerCase()]))].map((file) => `${base}/${file}.png`) : []);
  const src = $derived(sources[step]);
  const letter = $derived((label || name || "?").replace(/^weapon_/i, "").trim().charAt(0).toUpperCase() || "?");

  $effect(() => {
    sources.join();
    step = 0;
    loaded = false;
  });

  function failed() {
    loaded = false;
    step += 1;
  }
</script>

<span class="pic" style="--ph: {size}">
  <span class="ph" class:hide={loaded}>
    {#if kind === "weapon"}<Icon name="gun" size={Math.round(size * 0.8)} />{:else if kind === "money"}<Icon name="cash" size={Math.round(size * 0.8)} />{:else if kind === "vehicle"}<Icon name="car" size={Math.round(size * 0.8)} />{:else}<span class="letter">{letter}</span>{/if}
  </span>
  {#if src}
    {#key src}
      <img {src} alt="" draggable="false" loading="lazy" decoding="async" class:ready={loaded} onload={() => (loaded = true)} onerror={failed} />
    {/key}
  {/if}
  {#if piece}<span class="left"><UsesBar {piece} over /></span>{/if}
</span>

<style>
  .left {
    position: absolute;
    inset: 14% 14% 7%;
    pointer-events: none;
  }
</style>
