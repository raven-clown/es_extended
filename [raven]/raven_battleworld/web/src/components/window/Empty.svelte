<script>
  import { dissolve } from "../../lib/motion.js";

  // Stands where rows will be: a skeleton of the same rows once the wait can be seen, or why there is nothing
  let { waits = false, failed = false, rows = 8, height = 66, gap = 0, text = "", hint = "", L, onagain } = $props();
</script>

{#if waits}
  <div class="bones" style="--h:{height};--g:{gap}" out:dissolve={{ duration: 150 }}>
    {#each { length: rows } as _, i (i)}<div><i></i><i style="--w:{34 - ((i * 7) % 13)}%"></i><i></i></div>{/each}
  </div>
{:else}
  <div class="none" in:dissolve={{ duration: 200 }}>
    <span><b>{failed ? L.no_answer : text}</b>{failed ? "" : hint}</span>
    {#if failed}<button type="button" class="act" onclick={onagain}>{L.again}</button>{/if}
  </div>
{/if}

<style>
  .bones {
    position: absolute;
    inset: 0;
    overflow: hidden;
    animation: come 250ms linear 180ms both;
  }
  .bones div {
    display: grid;
    grid-template-columns: calc(38 * var(--u)) minmax(0, 1fr) calc(70 * var(--u));
    align-items: center;
    gap: calc(18 * var(--u));
    height: calc(var(--h) * var(--u));
    margin-bottom: calc(var(--g) * var(--u));
    padding: 0 calc(18 * var(--u));
  }
  i {
    width: var(--w, 100%);
    height: calc(14 * var(--u));
    border-radius: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.07);
  }
  i:first-child {
    height: calc(38 * var(--u));
    border-radius: calc(8 * var(--u));
  }
  span {
    display: grid;
    gap: calc(4 * var(--u));
  }
  b {
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  @keyframes come {
    from {
      opacity: 0;
    }
  }
</style>
