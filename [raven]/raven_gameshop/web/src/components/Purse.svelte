<script>
  import Art from "./Art.svelte";
  import { purse } from "../lib/game.svelte.js";
</script>

{#each purse() as thing (thing.id)}
  <span class="purse"><Art prize={thing} size={40} tone="var(--accent)" price /><b>{thing.held}</b><span>{thing.label}</span></span>
{/each}

<style>
  .purse {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-size: calc(16 * var(--u));
    white-space: nowrap;
    color: var(--text-2);
  }
  b {
    font-family: var(--font-head);
    font-size: calc(24 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
</style>
