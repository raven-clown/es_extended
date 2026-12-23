<script>
  import Case from "./Case.svelte";
  import { setOf, w } from "../../lib/shop.svelte.js";
  import { more } from "../../lib/scroll.js";

  let { section } = $props();

  const sets = $derived(section.sets.map(setOf).filter(Boolean));
</script>

<div class="shelf scroll" use:more>
  <div class="grid" class:few={sets.length < 5} style="--n:{Math.max(2, sets.length)}">
    {#each sets as set (set.index)}<Case {set} size={sets.length < 3 ? 290 : sets.length < 5 ? 210 : 160} />{:else}<p>{w("empty")}</p>{/each}
  </div>
</div>

<style>
  .shelf {
    height: 100%;
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    grid-auto-rows: minmax(calc(350 * var(--u)), auto);
    gap: calc(14 * var(--u));
    padding-bottom: calc(28 * var(--u));
  }
  .few {
    height: 100%;
    grid-template-columns: repeat(var(--n), minmax(0, 1fr));
    grid-auto-rows: minmax(0, calc(640 * var(--u)));
    padding-bottom: 0;
  }
  .few :global(.case) {
    justify-content: center;
  }
  p {
    margin: 0;
    font-size: calc(17 * var(--u));
    color: var(--text-2);
  }
</style>
