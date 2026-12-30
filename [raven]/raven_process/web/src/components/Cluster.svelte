<script>
  import Card from "./Card.svelte";
  import { swap } from "../lib/motion.js";

  // One card, or up to four small ones in the same room
  let { things, on = false, dim = false, id = "" } = $props();
  const shown = $derived(things.length > 4 ? [...things.slice(0, 3), { label: `+${things.length - 3}`, more: true, text: "" }] : things);
</script>

<div class="spot">
  {#key id}
    <div class="cluster" in:swap out:swap>
      {#each shown as thing}
        <Card {thing} {on} {dim} size={shown.length > 1 ? 41 : 86} />
      {/each}
    </div>
  {/key}
</div>

<style>
  .spot {
    display: grid;
    flex: none;
  }
  .cluster {
    grid-area: 1 / 1;
    display: flex;
    flex-wrap: wrap;
    align-content: center;
    justify-content: center;
    gap: calc(4 * var(--k));
    width: calc(86 * var(--k));
    height: calc(86 * var(--k));
  }
</style>
