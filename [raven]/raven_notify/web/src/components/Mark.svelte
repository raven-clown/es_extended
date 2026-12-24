<script>
  import Ring from "./Ring.svelte";
  import Tile from "./Tile.svelte";

  // What stands for the icon in a design. In a ring the time runs around it, a new run starts it over
  let { icon, how, length = 0, run = 0 } = $props();
</script>

{#if how === "tile"}
  <Tile {icon} />
{:else if how === "bare"}
  <Tile {icon} bare />
{:else if how === "ring"}
  {#key run}<Ring {length} drain><Tile {icon} bare /></Ring>{/key}
{:else if how === "dot"}
  <span class="dot"></span>
{/if}
