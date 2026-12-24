<script>
  let { x, y, now, all, side = "right" } = $props();
</script>

<div class="at {side} tally" style="left:calc({x} * var(--u));top:calc({y} * var(--u))">{now}<small>/ {all}</small></div>
