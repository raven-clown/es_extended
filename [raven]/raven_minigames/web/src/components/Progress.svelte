<script>
  // How far something is, with the number above it when there is one
  let { x, y, w = 110, value, text = "", side = "right" } = $props();
</script>

<div class="at {side} gauge" style="left:calc({x} * var(--u));top:calc({y} * var(--u));width:calc({w} * var(--u))">
  {#if text}<b>{text}</b>{/if}
  <i><i style="transform:translateX({(Math.min(1, Math.max(0, value)) - 1) * 100}%)"></i></i>
</div>
