<script>
  import { ease, reduced } from "../lib/motion.js";

  let { value = 0, format = (v) => String(v) } = $props();

  function roll(node, { dir }) {
    return {
      duration: reduced ? 0 : 220,
      easing: ease,
      css: (t) => `opacity: ${t}; transform: translateY(${(1 - t) * 6 * dir}px); filter: blur(${(1 - t) * 2}px);`,
    };
  }

  let prev = value;
  let dir = $state(1);
  $effect.pre(() => {
    dir = Number(value) >= Number(prev) ? 1 : -1;
    prev = value;
  });
</script>

<span class="num">
  {#key value}
    <span class="v" in:roll={{ dir }}>{format(value)}</span>
  {/key}
</span>

<style>
  .num {
    display: inline-grid;
    font-variant-numeric: tabular-nums;
  }
  .v {
    grid-area: 1 / 1;
  }
</style>
