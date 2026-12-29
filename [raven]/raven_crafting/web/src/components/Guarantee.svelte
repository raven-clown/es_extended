<script>
  import { t } from "../lib/state.svelte.js";
  import { fill } from "../lib/format.js";

  let { v } = $props();

  const at = $derived(v.guarantee);
</script>

{#if at}
  <div class="promise" class:due={at.due}>
    <span>{at.due ? t("guarantee_now") : fill(t("guarantee_left"), at.left)}</span>
    <div class="track r-bar"><i style="transform:translateX({(at.points / at.after) * 100 - 100}%)"></i></div>
  </div>
{/if}

<style>
  .promise {
    flex-shrink: 0;
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
    gap: calc(12 * var(--u));
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
  .promise.due {
    color: var(--ok);
  }
  .track {
    --fill: var(--ok);
    height: calc(7 * var(--u));
  }
</style>
