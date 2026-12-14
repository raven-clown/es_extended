<script>
  import Icon from "./Icon.svelte";
  import { app } from "../lib/state.svelte.js";

  let { item, icon = "bag", size = 40 } = $props();
  let failed = $state(false);
  let loaded = $state(false);
  let src = $derived(app.images && item ? `${app.images}/${item}.png` : "");

  $effect(() => {
    src;
    failed = false;
    loaded = false;
  });
</script>

<div class="img" style:--s={size}>
  {#if src && !failed}
    <img {src} alt="" class:loaded draggable="false" onload={() => (loaded = true)} onerror={() => (failed = true)} />
  {/if}
  {#if !src || failed || !loaded}
    <span class="fallback"><Icon name={icon} /></span>
  {/if}
</div>

<style>
  .img {
    position: relative;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    flex: none;
    display: grid;
    place-items: center;
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: contain;
    opacity: 0;
    filter: blur(3px);
    transition: opacity var(--dur) var(--ease), filter var(--dur) var(--ease);
  }
  img.loaded {
    opacity: 1;
    filter: none;
  }
  .fallback {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    font-size: calc(var(--s) * 0.5 * var(--u));
    color: var(--accent);
  }
</style>
