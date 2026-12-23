<script>
  import { t } from "../lib/state.svelte.js";
  import { fill } from "../lib/format.js";

  let { v } = $props();

  const at = $derived(v.guarantee);
</script>

{#if at}
  <div class="promise" class:due={at.due}>
    <span>{at.due ? t("guarantee_now") : fill(t("guarantee_left"), at.left)}</span>
    <div class="track"><i style="transform:scaleX({at.points / at.after})"></i></div>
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
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.07);
    overflow: hidden;
  }
  .track i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--ok);
    transform-origin: left;
    transition: transform var(--dur) var(--ease);
  }
  @media (prefers-reduced-motion: reduce) {
    .track i {
      transition: none;
    }
  }
</style>
