<script>
  import Card from "./Card.svelte";
  import { bank } from "../../lib/bank.svelte.js";

  // The chosen account lies in front, the others look out behind it
  const list = $derived(bank.accounts);
  const strip = $derived(list.length > 1 ? Math.min(48, 144 / (list.length - 1)) : 0);
  const order = $derived([...list.filter((a) => a.number !== bank.at), ...list.filter((a) => a.number === bank.at)].map((a) => a.number));
</script>

<div class="stack" style:height="{206 + strip * (list.length - 1)}px">
  {#each list as one (one.number)}
    {@const i = order.indexOf(one.number)}
    <div style:transform="translateY({i * strip}px)" style:z-index={i}><Card {one} front={one.number === bank.at} onclick={() => (bank.at = one.number)} /></div>
  {/each}
</div>

<style>
  .stack {
    position: relative;
    isolation: isolate;
  }
  .stack > div {
    position: absolute;
    inset: 0 0 auto;
    transition: transform var(--dur) var(--ease);
  }
</style>
