<script>
  import { tyreTone } from "../lib/view.js";

  let { x, y, width, height, round, value, limits, glow = 4 } = $props();

  const tone = $derived(tyreTone(value, limits));
</script>

<rect {x} {y} {width} {height} rx={round} style="fill:{tone};{value < limits.tyres ? `filter:drop-shadow(0 0 ${glow}px ${tone})` : ''}" />

<style>
  rect {
    transition: fill var(--dur) var(--ease);
  }
</style>
