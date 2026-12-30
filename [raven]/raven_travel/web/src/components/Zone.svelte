<script>
  import Place from "./Place.svelte";
  import { litOf } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";
  import { states } from "../lib/ui.svelte.js";

  let { cards } = $props();

  let pointed = $state(0);
  const lit = $derived(litOf(cards, states, pointed));
</script>

<div class="scroll fade" use:more>
  <div class="grid">
    {#each cards as card (card.index)}
      <Place {card} on={card.index === lit} point={() => (pointed = card.index)} />
    {/each}
  </div>
</div>

<style>
  .scroll {
    height: 100%;
    overflow-y: auto;
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: calc(14 * var(--u));
    padding: calc(4 * var(--u)) calc(22 * var(--u)) calc(22 * var(--u));
  }
</style>
