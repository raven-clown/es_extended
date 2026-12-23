<script>
  import { t } from "../lib/state.svelte.js";
  import { percent } from "../lib/format.js";
  import { named } from "../lib/view.svelte.js";

  let { v, left = false } = $props();

  const rows = $derived([...v.extras.map((thing) => ({ thing, text: t("extras") })), ...v.back.map((thing) => ({ thing, text: t("on_fail") }))]);
</script>

{#if rows.length > 0}
  <div class="also" class:left>
    {#each rows as row}
      <span class="chip">{row.text}<b>{named(row.thing)}{row.thing.chance != null ? ` ${percent(row.thing.chance)}%` : ""}</b></span>
    {/each}
  </div>
{/if}

<style>
  .also {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(6 * var(--u));
  }
  .chip {
    display: inline-flex;
    gap: calc(5 * var(--u));
    padding: calc(3 * var(--u)) calc(9 * var(--u));
    border-radius: calc(6 * var(--u));
    background: rgba(255, 255, 255, 0.04);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    line-height: 1.5;
    color: var(--muted);
    white-space: nowrap;
  }
  .chip b {
    font-weight: 500;
    color: var(--text);
  }
  .left {
    justify-content: flex-start;
  }
</style>
