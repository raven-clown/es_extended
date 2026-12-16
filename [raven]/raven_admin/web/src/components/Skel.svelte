<script>
  import { untrack } from "svelte";
  import { ms } from "../lib/motion.js";

  let { ready = false, kind = "rows", count = 8, height = 50, scroll = true, children } = $props();

  let revealed = $state(untrack(() => ready));
  let gone = $state(untrack(() => ready));
  let timer;

  $effect(() => {
    if (!ready || revealed) return;
    revealed = true;
    clearTimeout(timer);
    timer = setTimeout(() => (gone = true), ms("--reveal-dur", 400));
  });

  $effect(() => () => clearTimeout(timer));
</script>

<div class="t-skel skel-area" class:static={!scroll} class:is-revealed={revealed}>
  {#if !gone}
    <div class="t-skel-skeleton is-pulsing" class:tiles={kind === "tiles"} aria-hidden="true">
      {#if kind === "tiles"}
        {#each { length: count } as _, i (i)}
          <div class="sk-tile"><b></b><i style="width: {50 + ((i * 17) % 35)}%; margin: 0 auto"></i></div>
        {/each}
      {:else if kind === "profile"}
        <div class="sk-row" style="--h: 104"><i class="dot" style="width: calc(68 * var(--u)); height: calc(68 * var(--u))"></i><span class="lines"><i style="width: 34%; height: calc(14 * var(--u))"></i><i style="width: 18%"></i><i style="width: 52%"></i></span></div>
        <div class="sk-row" style="--h: 50"><span class="lines"><i style="width: 100%"></i></span></div>
        <div class="sk-row" style="--h: 32"><span class="lines"><i style="width: 46%"></i></span></div>
        <div class="sk-block"><i style="width: 22%"></i><i style="width: 100%; height: calc(46 * var(--u)); border-radius: var(--r-control)"></i></div>
        <div class="sk-block"><i style="width: 18%"></i><i style="width: 92%"></i><i style="width: 84%"></i><i style="width: 88%"></i></div>
      {:else}
        {#each { length: count } as _, i (i)}
          <div class="sk-row" style="--h: {height}"><i class="dot"></i><span class="lines"><i style="width: {40 + ((i * 23) % 40)}%"></i><i style="width: {22 + ((i * 13) % 30)}%"></i></span></div>
        {/each}
      {/if}
    </div>
  {/if}
  <div class="t-skel-content">
    {@render children?.()}
  </div>
</div>
