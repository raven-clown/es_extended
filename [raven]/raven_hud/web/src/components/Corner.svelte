<script>
  import { part, stepOf } from "../lib/dial.js";
  import { DANGER, gears, signs, toneOf } from "../lib/view.js";
  import Figure from "./Figure.svelte";
  import Icon from "./Icon.svelte";
  import Medal from "./Medal.svelte";
  import Signs from "./Signs.svelte";
  import Sweep from "./Sweep.svelte";
  import Ticks from "./Ticks.svelte";

  let { car, texts, features, limits, units } = $props();

  const FROM = 142;
  const SWEEP = 256;
  const hot = $derived(car.rpm >= limits.revs);
  const step = $derived(stepOf(car.top));
  const gear = $derived(gears(car.gear, car.gears)[1]);
  const list = $derived(signs(car, features));
  // The two lights of the tank and the engine at the bottom of the large dial
  const low = $derived(
    [
      { sign: "fuel", from: 127, sweep: -30, value: car.fuel, x: 81 },
      { sign: "engine", from: 53, sweep: 30, value: car.body, x: 163 },
    ].filter(({ value }) => typeof value === "number"),
  );
</script>

<div class="corner">
  <Medal x={92} y={58} r={58}>
    {#snippet art()}<Figure {car} {texts} {limits} {units} />{/snippet}
  </Medal>
  <Medal x={76} y={188} r={76}>
    {#snippet art()}
      <Sweep id="corner-revs" center={76} radius={53} from={115} sweep={195} share={part(car.rpm, 8)} width={19} color={hot && DANGER} />
      <Ticks center={76} radius={69} from={115} sweep={195} top={8} step={1} small={0.5} inset={16} size={12} hot={limits.revs} reached={car.rpm} />
      <circle class="hole-face" cx="76" cy="76" r="35" stroke="rgba(255,255,255,.13)" />
    {/snippet}
    <div class="big gear" class:hot>{gear}</div>
    <div class="little times">{texts.revs}</div>
  </Medal>
  <Medal x={248} y={130} r={130}>
    {#snippet art()}
      <Sweep id="corner-speed" center={130} radius={97} from={FROM} sweep={SWEEP} share={part(car.speed, car.top)} width={31} />
      <Ticks center={130} radius={121} from={FROM} sweep={SWEEP} top={car.top || 280} {step} small={step / 4} inset={24} size={14} />
      {#each low as one (one.sign)}
        <Sweep center={130} radius={117} from={one.from} sweep={one.sweep} share={one.value / 100} width={7} color={toneOf(one.value, limits)} rest="rgba(255,255,255,.12)" calm />
      {/each}
      <circle class="hole-face" cx="130" cy="130" r="71" stroke="rgba(255,255,255,.15)" />
      <circle cx="130" cy="130" r="66" fill="none" stroke="rgba(255,255,255,.06)" stroke-width="5" stroke-dasharray="1 4.5" />
    {/snippet}
    {#each low as one (one.sign)}
      <span class="low" style="left:calc({one.x} * var(--u));color:{toneOf(one.value, limits, '#c9d6e8')}"><Icon name={one.sign} size={16} /></span>
    {/each}
    <Signs list={list.above} style="left:0;right:0;top:calc(79 * var(--u))" />
    <div class="big speed">{car.speed ?? 0}</div>
    <div class="little unit">{texts[units]}</div>
    <Signs list={list.below} size={16} style="left:0;right:0;top:calc(167 * var(--u))" />
  </Medal>
</div>

<style>
  .corner {
    --u: calc(var(--p) * var(--scale) * var(--corner-scale) * 0.78);
    position: absolute;
    right: calc(var(--corner-right) * var(--p) + 2 * var(--u));
    bottom: calc(var(--corner-bottom) * var(--p) + 14 * var(--u));
    width: calc(378 * var(--u));
    height: calc(264 * var(--u));
  }
  .gear {
    top: calc(58 * var(--u));
    font-size: calc(30 * var(--u));
    line-height: calc(36 * var(--u));
    transition: color var(--dur) var(--ease);
  }
  .gear.hot {
    color: rgb(var(--red-rgb));
  }
  .times {
    left: calc(24 * var(--u));
    top: calc(124 * var(--u));
    font-size: calc(11 * var(--u));
  }
  .speed {
    top: calc(99 * var(--u));
    font-size: calc(50 * var(--u));
    line-height: calc(50 * var(--u));
  }
  .unit {
    top: calc(148 * var(--u));
  }
  .low {
    position: absolute;
    top: calc(212 * var(--u));
    transition: color var(--dur) var(--ease);
  }
</style>
