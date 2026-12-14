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

<div class="img" class:is-revealed={status === "ok"} style:--s={size}>
  <span class="fallback"><Icon name={icon} /></span>
  {#if src && status !== "fail"}
    <img {src} alt="" draggable="false" onload={loaded} onerror={failed} />
  {/if}
</div>

<style>
  .img {
    position: relative;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    flex: none;
  }
  .fallback,
  img {
    position: absolute;
    inset: 0;
    transition:
      opacity var(--reveal-dur) var(--reveal-ease),
      filter var(--reveal-dur) var(--reveal-ease);
  }
  .fallback {
    display: grid;
    place-items: center;
    font-size: calc(var(--s) * 0.5 * var(--u));
    color: var(--accent);
    opacity: 1;
    filter: blur(0);
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: contain;
    opacity: 0;
    filter: blur(var(--reveal-blur));
  }
  .is-revealed .fallback {
    opacity: 0;
    filter: blur(var(--reveal-blur));
  }
  .is-revealed img {
    opacity: 1;
    filter: blur(0);
  }

  @media (prefers-reduced-motion: reduce) {
    .fallback,
    img {
      transition: none;
    }
  }
</style>
