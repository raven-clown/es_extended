<script>
  import { moves } from "../lib/game.svelte.js";

  let { size = 48, wide = 220 } = $props();
</script>

<div class="go" style="--s:{size};--w:{wide}">
  {#each moves() as m (m.key)}
    <button type="button" class={m.main ? "main r-go" : "r-pill"} disabled={m.off} onclick={m.run}>{m.label}{#if m.times}<em>x{m.times}</em>{/if}</button>
  {/each}
</div>

<style>
  .go {
    display: flex;
    gap: calc(8 * var(--u));
  }
  button {
    flex: 1 1 auto;
    height: calc(var(--s) * var(--u));
    padding: 0 calc(22 * var(--u));
    justify-content: center;
    font-family: var(--font-head);
    font-size: calc(var(--s) * 0.34 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .main {
    min-width: calc(var(--w) * var(--u));
  }
  em {
    margin-left: calc(6 * var(--u));
    font-style: normal;
  }
</style>
