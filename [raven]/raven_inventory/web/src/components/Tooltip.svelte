<script>
  import { tip } from "../lib/tip.svelte.js";

  let width = $state(0);
  let height = $state(0);

  const gap = 8;
  const below = $derived(tip.top - height - gap < 8);
  const left = $derived(Math.min(Math.max(8, tip.x - width / 2), window.innerWidth - width - 8));
  const top = $derived(below ? tip.bottom + gap : tip.top - height - gap);
</script>

<div
  class="tip"
  class:open={tip.open}
  class:below
  role="tooltip"
  aria-hidden={!tip.open}
  bind:clientWidth={width}
  bind:clientHeight={height}
  style="left: {left}px; top: {top}px"
>
  <div class="title">{tip.title}</div>
  {#each tip.lines as line}
    <div class="line" class:warn={line?.warn}>{line?.text ?? line}</div>
  {/each}
</div>

<style>
  .tip {
    position: fixed;
    z-index: 9100;
    max-width: calc(220 * var(--u));
    padding: calc(7 * var(--u)) calc(10 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(17, 20, 28, 0.98);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 calc(12 * var(--u)) calc(30 * var(--u)) calc(-10 * var(--u)) rgba(0, 0, 0, 0.75);
    pointer-events: none;
    opacity: 0;
    transform: translateY(calc(4 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  .tip.below {
    transform: translateY(calc(-4 * var(--u)));
  }
  .tip.open {
    opacity: 1;
    transform: none;
  }
  .title {
    font-family: var(--font-head);
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .line {
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    font-variant-numeric: tabular-nums;
    line-height: 1.35;
    color: var(--muted);
  }
  .line.warn {
    color: var(--red);
  }
</style>
