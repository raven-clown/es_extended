<script>
  import { at, nearest } from "../lib/dial.js";
  import { has, winds } from "../lib/view.js";
  import top from "../pic/top.webp";
  import Ticks from "./Ticks.svelte";
  import Tyre from "./Tyre.svelte";

  // What stands in a circle of 116: the vehicle with its tyres and doors, a compass, or the height
  let { car, texts, limits, units, numbers = true } = $props();

  const C = 58;
  const SPOTS = [
    [34, 34],
    [76, 34],
    [34, 67],
    [76, 67],
  ];
  const ON_BIKE = [
    [54, 22],
    [54, 74],
  ];
  const DOORS = [
    [-1, 51],
    [1, 51],
    [-1, 62],
    [1, 62],
  ];
  const LINES = Array.from({ length: 36 }, (_, i) => [at(C, 50, i * 10), at(C, i % 9 ? 46 : 43, i * 10)].map((two) => two.join(" ")).join("L"));

  const points = $derived(winds(texts));
  let turned = 0;
  const heading = $derived.by(() => (turned = nearest(turned, car.heading || 0)));
  const height = $derived((car.height || 0).toLocaleString("en-US"));
</script>

{#if car.kind === "plane"}
  <Ticks center={C} radius={50} from={-90} sweep={324} top={9} step={1} small={0.5} inset={17} size={11} skip={numbers ? [4, 5, 6] : []} />
  <g class="turns" style="transform:translate(58px,58px) rotate({((car.height || 0) / 10000) * 360 - 90}deg)">
    <path d="M0-2L38-.6V.6L0 2Z" fill="#f4f8ff" />
    <path d="M0 0H38" stroke="var(--accent)" />
  </g>
  <circle cx={C} cy={C} r="5" fill="#fff" />
  {#if numbers}<text x={C} y="87" text-anchor="middle" font-size="14" font-weight="600" fill="#fff">{height} {units === "mph" ? texts.feet : texts.metres}</text>{/if}
{:else if car.kind === "boat"}
  <g class="turns" style="transform:translate(58px,58px) rotate({-heading}deg)">
    <g transform="translate(-58 -58)">
      {#each LINES as line, i (i)}
        <path d="M{line}" stroke="#8fa0b8" />
      {/each}
    </g>
    {#each points as point (point.angle)}
      <g transform="rotate({point.angle}) translate(0 -37)">
        <text class="point" class:north={point.angle === 0} style="transform:rotate({heading - point.angle}deg)" y="4.5" text-anchor="middle" font-size="13" font-weight="600">{point.text}</text>
      </g>
    {/each}
  </g>
  <path d="M58 40l9 30-9-5-9 5z" fill="#eef4ff" />
{:else if car.kind === "bike"}
  <path d="M58 45V73M45 41Q58 47 71 41" stroke="#aebbd0" stroke-width="4.5" stroke-linecap="round" fill="none" />
  <ellipse cx="58" cy="57" rx="6.5" ry="11" fill="#3a4454" stroke="#7d8aa0" />
  {#each car.tyres || [] as value, i (i)}
    <Tyre x={ON_BIKE[i][0]} y={ON_BIKE[i][1]} width={6} height={16} round={2.2} {value} {limits} />
  {/each}
{:else}
  <image href={top} x="34.5" y="11" width="47" height="94" />
  {#if car.turn}
    <g class="blink lamps">
      {#if car.turn !== 2}<path d="M39.500 19.500q.5-3.500 4-4M39.800 94q.8 6 4 8" />{/if}
      {#if car.turn !== 1}<path d="M76.500 19.500q-.5-3.500-4-4M76.200 94q-.8 6-4 8" />{/if}
    </g>
  {/if}
  {#each DOORS as [side, y], i (i)}
    <path class="door" class:open={has(car.doors, i)} d="M{C + side * 15} {y}l{side * 14} 6" />
  {/each}
  {#each car.tyres || [] as value, i (i)}
    <Tyre x={SPOTS[i][0]} y={SPOTS[i][1]} width={6} height={16} round={2.2} {value} {limits} />
  {/each}
{/if}

<style>
  .turns {
    transform-origin: 0 0;
    transition: transform var(--needle);
  }
  .point {
    fill: #dbe5f3;
    transition: transform var(--needle);
  }
  .north {
    fill: var(--lit);
  }
  .door {
    stroke: var(--accent);
    stroke-width: 2.6;
    stroke-linecap: round;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .door.open {
    opacity: 1;
  }
  .lamps {
    fill: none;
    stroke: rgb(var(--warn-rgb));
    stroke-width: 3;
    stroke-linecap: round;
  }
</style>
