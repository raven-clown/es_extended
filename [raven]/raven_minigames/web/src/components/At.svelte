<script>
  // Puts page elements on a place of the scene, in the units of its drawing
  let { x, y, side = "center", children } = $props();
</script>

<div class="at {side}" style="left:calc({x} * var(--u));top:calc({y} * var(--u))">{@render children()}</div>
