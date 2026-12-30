<script>
  import { arc, light } from "../lib/dial.js";

  // An arc that is filled up to share, 0 to 1. calm is for what changes seldom, id for one that is lit towards its end
  let { center, radius, from, sweep, share, width, color, rest = "rgba(255,255,255,.075)", calm = false, id } = $props();

  const path = $derived(arc(center, radius, from, sweep));
</script>

{#if id}
  <defs>
    <linearGradient {id} gradientUnits="userSpaceOnUse" {...light(center, radius, from, sweep * Math.max(share, 0.1))}><stop class="dark-end" /><stop class="light-end" offset="1" /></linearGradient>
  </defs>
{/if}
<path class="rest" d={path} stroke={rest} stroke-width={width} />
<path class="sweep" class:calm d={path} pathLength="1" stroke-width={width} stroke-dasharray="{share} 2" style="stroke:{color || `url(#${id})`};opacity:{share > 0.001 ? 1 : 0}" />
