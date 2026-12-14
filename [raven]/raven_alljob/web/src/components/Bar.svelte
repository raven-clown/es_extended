<script>
  let { value = 0, max = 1, tone = "accent" } = $props();
  let ratio = $derived(max > 0 ? Math.max(0, Math.min(1, value / max)) : 1);
</script>

<div class="bar" data-tone={tone}>
  <span class="fill" style:transform={`scaleX(${ratio})`}></span>
</div>

<style>
  .bar {
    width: 100%;
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.06);
    overflow: hidden;
  }
  .fill {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transform-origin: left center;
    transition:
      transform var(--subtle-dur, 455ms) var(--ease),
      background-color var(--dur) var(--ease);
  }
  .bar[data-tone="ok"] .fill {
    background: var(--ok);
  }
  .bar[data-tone="warn"] .fill {
    background: var(--warn);
  }
</style>
