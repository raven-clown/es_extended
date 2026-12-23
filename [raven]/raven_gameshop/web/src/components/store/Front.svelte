<script>
  import Banner from "./Banner.svelte";
  import Case from "./Case.svelte";
  import Pack from "./Pack.svelte";
  import { go, levels, packages, setOf, shop, w } from "../../lib/shop.svelte.js";

  const packs = $derived(packages().filter((pack) => pack.left !== 0));
  const levelOf = $derived(levels(packages()));
  const beside = $derived(shop.store.featured.map(setOf).filter(Boolean).slice(0, 2));
  const below = $derived(shop.store.sections[0]);

  function take(pack) {
    shop.pack = pack.index;
    go("topup");
  }
</script>

<div class="front" class:alone={beside.length === 0}>
  <Banner />
  {#if beside.length > 0}<div class="beside">{#each beside as set (set.index)}<Case {set} wide size={118} />{/each}</div>{/if}
  <section>
    {#if packs.length > 0}
      <h2>{w("packages")}<button type="button" onclick={() => go("topup")}>{w("all")}</button></h2>
      <div class="row">{#each packs.slice(0, 5) as pack (pack.index)}<Pack {pack} level={levelOf(pack)} art={104} onpick={take} />{/each}</div>
    {:else if below}
      <h2>{below.label}<button type="button" onclick={() => go(below.name)}>{w("all")}</button></h2>
      <div class="row">{#each below.sets.map(setOf).filter(Boolean).slice(0, 4) as set (set.index)}<Case {set} wide size={104} />{/each}</div>
    {/if}
  </section>
</div>

<style>
  .front {
    height: 100%;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(430 * var(--u));
    grid-template-rows: minmax(0, 1fr) calc(286 * var(--u));
    gap: calc(16 * var(--u));
  }
  .alone {
    grid-template-columns: minmax(0, 1fr);
  }
  .beside {
    display: grid;
    grid-auto-rows: minmax(0, 1fr);
    gap: calc(16 * var(--u));
    min-height: 0;
  }
  section {
    grid-column: 1 / -1;
    display: flex;
    flex-direction: column;
    min-height: 0;
  }
  h2 {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    margin: calc(4 * var(--u)) 0 calc(10 * var(--u));
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
  }
  h2 button {
    padding: 0;
    border: 0;
    background: none;
    font-family: var(--font-body);
    font-size: calc(16 * var(--u));
    color: var(--accent);
    cursor: pointer;
  }
  .row {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-auto-columns: minmax(0, 1fr);
    grid-auto-flow: column;
    gap: calc(12 * var(--u));
  }
</style>
