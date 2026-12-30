<script>
  import { swap } from "../lib/motion.js";
  import { odds } from "../lib/rules.js";
  import { ui } from "../lib/state.svelte.js";

  let { thing, on = false, size = 86, dim = false } = $props();

  let broken = $state(null);
  const src = $derived(thing.name ? `${ui.images}/${thing.name}.png` : null);
  const letter = $derived(thing.more ? thing.label : (Array.from(String(thing.label || "?").trim())[0] || "?").toUpperCase());
</script>

<div class="r-card card" class:on={on && !thing.maybe && !thing.more} class:dim={dim || thing.dim} style="--w:{size}" title={thing.label}>
  <i class="r-floor"></i>
  {#key src ?? thing.label}
    <div class="face" out:swap>
      {#if src && broken !== src}
        <img {src} alt="" draggable="false" onload={({ currentTarget }) => (currentTarget.style.opacity = 1)} onerror={({ currentTarget }) => (broken = currentTarget.getAttribute("src"))} />
      {:else}
        <span>{letter}</span>
      {/if}
    </div>
  {/key}
  {#if thing.maybe && size > 60}<em>{odds(thing)}</em>{/if}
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
  .face {
    position: absolute;
    inset: 0;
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
  span {
    display: grid;
    place-items: center;
    font-weight: 600;
    font-size: calc(var(--w) * 0.34 * var(--k));
    color: var(--text-2);
    text-shadow: 0 1px 3px #000;
  }
  em {
    position: absolute;
    left: 7%;
    top: 5%;
    font-style: normal;
    font-weight: 600;
    font-size: calc(13 * var(--k));
    line-height: 1.15;
    color: #ffffff;
    text-shadow:
      0 1px 3px #000,
      0 0 3px #000;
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
