<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/state.svelte.js";
  import { act, busy } from "../lib/game.svelte.js";

  let { g, size = 26 } = $props();
</script>

{#if g.target}
  <button type="button" class="lock" class:on={g.locked} disabled={busy()} style="--s:{size}" onclick={() => act.lock(g.prize.id)} aria-pressed={g.locked} aria-label={t(g.locked ? "locked" : "lock")} title={t(g.locked ? "locked" : "lock")}><Icon name="lock" size={size * 0.54} /></button>
{/if}

<style>
  .lock {
    display: grid;
    place-items: center;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    padding: 0;
    border: 0;
    border-radius: 28%;
    background: var(--surface-3);
    box-shadow: 0 0 0 1px var(--line-strong);
    color: var(--text-2);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .lock:hover:not(:disabled) {
    color: var(--text);
  }
  .on,
  .on:hover:not(:disabled) {
    background: var(--accent);
    color: #04121d;
  }
</style>
