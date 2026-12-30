<script>
  // x and y are its middle, inside the part it belongs to
  let { x, y, r, red = false, art, children } = $props();
</script>

<div class="medal" style="left:calc({x - r} * var(--u));top:calc({y - r} * var(--u));width:calc({2 * r} * var(--u));height:calc({2 * r} * var(--u))">
  <div class="face"></div>
  <div class="face red" class:on={red}></div>
  <svg viewBox="0 0 {2 * r} {2 * r}">{@render art()}</svg>
  {@render children?.()}
</div>
