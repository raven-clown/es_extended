<script>
  import { SOLID } from "../lib/icons.js";
  import { dissolve } from "../lib/motion.js";
  import Medal from "./Medal.svelte";
  import Sweep from "./Sweep.svelte";

  let { x, name, value, low } = $props();
</script>

<div transition:dissolve>
  <Medal {x} y={41} r={30} red={low}>
    {#snippet art()}
      <Sweep center={30} radius={24.5} from={135} sweep={270} share={value / 100} width={5} color={low ? "rgb(var(--red-rgb))" : "var(--accent)"} rest="rgba(255,255,255,.10)" calm />
      <svg x="20" y="14" width="20" height="20" viewBox="0 0 24 24" fill="#fff"><path d={SOLID[name]} fill-rule="evenodd" /></svg>
    {/snippet}
    <div class="value" class:low>{value}</div>
  </Medal>
</div>

<style>
  .value {
    position: absolute;
    left: calc(11 * var(--u));
    top: calc(43 * var(--u));
    width: calc(38 * var(--u));
    height: calc(21 * var(--u));
    border-radius: calc(10 * var(--u));
    background: #070a10;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
    text-align: center;
    font-size: calc(15.5 * var(--u));
    font-weight: 600;
    line-height: calc(21 * var(--u));
    transition: color var(--dur) var(--ease);
  }
  .low {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.8);
    color: rgb(var(--red-rgb));
  }
</style>
