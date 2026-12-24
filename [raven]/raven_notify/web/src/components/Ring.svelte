<script>
  // Fills up in length ms, or empties when drain is set. delay below 0 starts it in the middle. Without length it stays full
  let { length = 0, delay = 0, drain = false, state = "", children } = $props();
</script>

<div class="ring {state}">
  <svg class="track" viewBox="0 0 64 64" aria-hidden="true">
    <circle cx="32" cy="32" r="28" />
    <circle
      class="arc"
      class:drain
      class:still={!length}
      cx="32"
      cy="32"
      r="28"
      pathLength="1"
      style={length ? `animation-duration:${length}ms;animation-delay:${delay}ms` : ""}
    />
  </svg>
  <div class="core">{@render children()}</div>
</div>
