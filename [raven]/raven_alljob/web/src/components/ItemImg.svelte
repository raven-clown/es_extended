<script module>
  const good = new Set();
  const bad = new Set();
</script>

<script>
  import Icon from "./Icon.svelte";
  import { app } from "../lib/state.svelte.js";

  let { item, icon = "bag", size = 40 } = $props();
  let src = $derived(app.images && item ? `${app.images}/${item}.png` : "");
  let status = $state("loading");

  $effect.pre(() => {
    status = !src || bad.has(src) ? "fail" : good.has(src) ? "ok" : "loading";
  });

  function loaded() {
    good.add(src);
    status = "ok";
  }

  function failed() {
    bad.add(src);
    status = "fail";
  }
</script>

<div class="img" style:--s={size}>
  {#if src && status !== "fail"}
    <img {src} alt="" class:on={status === "ok"} draggable="false" onload={loaded} onerror={failed} />
  {/if}
  <span class="fallback" class:on={status === "fail"}><Icon name={icon} /></span>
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
    transition: opacity var(--dur) var(--ease);
  }
  img.on {
    opacity: 1;
  }
  .fallback {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    font-size: calc(var(--s) * 0.5 * var(--u));
    color: var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .fallback.on {
    opacity: 1;
  }
</style>
