<script>
  // over: along the lower edge of a picture, whose box has to be positioned
  let { piece, number = false, over = false } = $props();

  const part = $derived(Math.max(0, Math.min(1, piece.left / (piece.max || 1))));
</script>

<span class="uses" class:over>
  <i class="track"><i class="fill" style="transform: translateX({(part - 1) * 100}%)"></i></i>
  {#if number}<b>{piece.left}</b>{/if}
</span>

<style>
  .uses {
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(5 * var(--u));
    pointer-events: none;
  }
  .over {
    position: absolute;
    right: 4%;
    bottom: 0;
    left: 4%;
    z-index: 1;
    width: auto;
    height: 9%;
    min-height: calc(2 * var(--u));
    max-height: calc(4 * var(--u));
  }
  .track {
    flex: 1;
    min-width: 0;
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.16);
    overflow: hidden;
  }
  .over .track {
    height: 100%;
    background: rgba(58, 64, 78, 0.92);
  }
  .fill {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: 999px;
    background: var(--accent);
    transition: transform var(--dur, 250ms) var(--ease);
  }
  b {
    min-width: calc(7 * var(--u));
    font-family: var(--font-head, inherit);
    font-size: calc(10 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    line-height: 1;
    text-align: right;
    color: var(--text);
  }
  @media (prefers-reduced-motion: reduce) {
    .fill {
      transition: none;
    }
  }
</style>
