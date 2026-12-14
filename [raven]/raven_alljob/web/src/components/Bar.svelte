<script>
  let { value = 0, max = 1, tone = "accent", thin = false } = $props();
  let pct = $derived(max > 0 ? Math.max(0, Math.min(100, (value / max) * 100)) : 100);
</script>

<div class="bar" class:thin data-tone={tone}>
  <div class="fill" style:transform={`scaleX(${pct / 100})`}></div>
</div>

<style>
  .bar {
    position: relative;
    height: calc(6 * var(--u));
    border-radius: var(--r-pill);
    background: var(--well);
    box-shadow: inset 0 calc(1 * var(--u)) calc(2 * var(--u)) rgba(0, 0, 0, 0.5), 0 0 0 calc(1 * var(--u)) var(--line);
    overflow: hidden;
  }
  .bar.thin {
    height: calc(4 * var(--u));
  }
  .fill {
    position: absolute;
    inset: 0;
    transform-origin: left center;
    border-radius: inherit;
    background: linear-gradient(90deg, rgba(var(--accent-rgb), 0.7), var(--accent));
    box-shadow: 0 0 calc(10 * var(--u)) rgba(var(--accent-rgb), 0.45);
    transition: transform 500ms var(--ease), background var(--dur) var(--ease);
  }
  .bar[data-tone="ok"] .fill {
    background: linear-gradient(90deg, rgba(62, 207, 142, 0.7), var(--ok));
    box-shadow: 0 0 calc(10 * var(--u)) rgba(62, 207, 142, 0.35);
  }
  .bar[data-tone="warn"] .fill {
    background: linear-gradient(90deg, rgba(245, 181, 69, 0.7), var(--warn));
    box-shadow: 0 0 calc(10 * var(--u)) rgba(245, 181, 69, 0.35);
  }
  .bar[data-tone="muted"] .fill {
    background: var(--surface-3);
    box-shadow: none;
  }
</style>
