<script>
  import { ui } from "../lib/state.svelte.js";

  let { thing, on = false, size = 86, dim = false } = $props();

  let broken = $state(false);
  let loaded = $state(false);
  const src = $derived(thing.name ? `${ui.images}/${thing.name}.png` : null);
  $effect.pre(() => {
    src;
    broken = loaded = false;
  });
  const letter = $derived(thing.more ? thing.label : (Array.from(String(thing.label || "?").trim())[0] || "?").toUpperCase());
</script>

<div class="r-card card" class:on class:dim style="--w:{size}" title={thing.label}>
  <i class="r-floor"></i>
  {#if src && !broken}
    <img {src} alt="" draggable="false" class:loaded onload={() => (loaded = true)} onerror={() => (broken = true)} />
  {:else}
    <span>{letter}</span>
  {/if}
  <b>{thing.text}</b>
</div>

<style>
  .card {
    flex: none;
    overflow: hidden;
    width: calc(var(--w) * var(--k));
    height: calc(var(--w) * var(--k));
    border-radius: calc(min(14, var(--w) * 0.17) * var(--k));
    transition: opacity var(--in) var(--ease);
  }
  .dim {
    opacity: 0.55;
  }
  .r-floor {
    bottom: 8%;
    width: 78%;
    height: 26%;
  }
  img,
  span {
    position: absolute;
    left: 8%;
    top: 3%;
    width: 84%;
    height: 84%;
  }
  img {
    object-fit: contain;
    opacity: 0;
    filter: drop-shadow(0 calc(6 * var(--k)) calc(8 * var(--k)) rgba(0, 0, 0, 0.6));
    transition: opacity var(--in) var(--ease);
  }
  .loaded {
    opacity: 1;
  }
  span {
    display: grid;
    place-items: center;
    font-weight: 600;
    font-size: calc(var(--w) * 0.34 * var(--k));
    color: var(--text-2);
    text-shadow: 0 1px 3px #000;
  }
  b {
    position: absolute;
    right: 9%;
    bottom: 5%;
    font-weight: 600;
    font-size: calc(max(13, var(--w) * 0.186) * var(--k));
    line-height: 1.15;
    text-shadow:
      0 1px 3px #000,
      0 0 2px #000;
  }
</style>
