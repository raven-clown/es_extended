<script>
  // A line with a stop that moves along it. It fills up in length ms, or empties when drain is set
  let { length, delay = 0, drain = false, state = "", children } = $props();

  const time = $derived(`animation-duration:${length}ms;animation-delay:${delay}ms`);
</script>

<div class="path {state}" class:drain>
  <div class="go" style={time}></div>
  <div class="ride" style={time}><span class="stop" class:holds={children}>{@render children?.()}</span></div>
</div>
