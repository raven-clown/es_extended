<script>
  let { value = 0, max = 1, tone = "accent" } = $props();
  let ratio = $derived(max > 0 ? Math.max(0, Math.min(1, value / max)) : 1);
</script>

<div class="r-bar" data-tone={tone}>
  <i style:transform={`translateX(${ratio * 100 - 100}%)`}></i>
</div>

<style>
  .r-bar {
    height: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.12);
  }
  i {
    transition: transform var(--subtle-dur, 455ms) var(--ease), background-color var(--dur) var(--ease);
  }
  [data-tone="ok"] {
    --fill: var(--ok);
  }
  [data-tone="warn"] {
    --fill: var(--warn);
  }
</style>
