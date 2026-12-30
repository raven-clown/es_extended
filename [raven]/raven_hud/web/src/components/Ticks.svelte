<script>
  import { ticks } from "../lib/dial.js";

  // hot is where the red part starts, reached is where the needle stands: a number under a red band is white
  let { center, radius, from, sweep, top, step, small, inset, size = 12, skip, hot = Infinity, reached = -1, lines = true } = $props();

  const list = $derived(ticks({ center, radius, from, sweep, top, step, small, inset, skip }));
</script>

{#each list as tick (tick.value)}
  {#if lines}
    <path
      d={tick.line}
      stroke={tick.value >= hot ? "rgb(var(--red-rgb))" : tick.large ? "#fff" : "#a4afc0"}
      stroke-width={tick.large ? 1.8 : 1}
      stroke-opacity={tick.large ? 1 : 0.65}
    />
  {/if}
  {#if tick.x !== undefined}
    <text x={tick.x} y={tick.y + size * 0.36} text-anchor="middle" font-size={size} font-weight="600" class:hot={tick.value >= hot && tick.value > reached}>{tick.value}</text>
  {/if}
{/each}

<style>
  text {
    fill: #ffffff;
  }
  .hot {
    fill: rgb(var(--red-rgb));
    fill-opacity: 0.85;
  }
</style>
