<script>
  import Card from "./Card.svelte";

  // One card, or up to four small ones in the same room
  let { things, on = false, dim = false } = $props();
  const shown = $derived(things.length > 4 ? [...things.slice(0, 3), { label: `+${things.length - 3}`, more: true, text: "" }] : things);
</script>

<div class="cluster">
  {#each shown as thing}
    <Card {thing} {on} {dim} size={shown.length > 1 ? 41 : 86} />
  {/each}
</div>

<style>
  .cluster {
    display: flex;
    flex: none;
    flex-wrap: wrap;
    align-content: center;
    justify-content: center;
    gap: calc(4 * var(--k));
    width: calc(86 * var(--k));
    height: calc(86 * var(--k));
  }
</style>
