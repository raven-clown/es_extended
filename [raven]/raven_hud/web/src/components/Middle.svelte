<script>
  import { part } from "../lib/dial.js";
  import { rise } from "../lib/motion.js";
  import { DANGER, flatText, gears, sides, toneOf, wind } from "../lib/view.js";
  import car_ from "../pic/car.webp";
  import braking from "../pic/car_brake.webp";
  import turning from "../pic/car_left.webp";
  import Figure from "./Figure.svelte";
  import Icon from "./Icon.svelte";
  import Medal from "./Medal.svelte";
  import Signs from "./Signs.svelte";
  import Sweep from "./Sweep.svelte";
  import Ticks from "./Ticks.svelte";
  import Tyre from "./Tyre.svelte";

  let { car, texts, features, limits, units } = $props();

  const FROM = 128;
  const SWEEP = 284;
  const TYRES = [
    [39.5, 62],
    [111.5, 62],
    [35.5, 84],
    [115.5, 84],
  ];
  const hot = $derived(car.rpm >= limits.revs);
  const [before, gear, after] = $derived(gears(car.gear, car.gears));
  const list = $derived(sides(car, features));
  const flat = $derived(features.flat ? flatText(car.tyres, texts) : "");
  const left = $derived(car.turn === 1 || car.turn === 3);
  const right = $derived(car.turn === 2 || car.turn === 3);
</script>

{#snippet amount(x, sign, value)}
  {#if typeof value === "number"}
    <div class="amount" style="left:calc({x} * var(--u));color:{toneOf(value, limits, '#e8edf5')}">
      <Icon name={sign} size={14} />
      <div class="bar"><i style="transform:translateX({value - 100}%);background-color:{toneOf(value, limits)}"></i></div>
      <span>{value}%</span>
    </div>
  {/if}
{/snippet}

{#snippet arrow(x, on, mirrored)}
  <svg class="arrow" class:blink={on} class:on style="left:calc({x} * var(--u))" viewBox="0 0 18 16">
    <path transform="translate(9 8) scale({mirrored ? -0.8 : 0.8} .8)" d="M-8-3.5H1V-9L10 0 1 9V3.500H-8Z" />
  </svg>
{/snippet}

<div class="middle">
  <div class="plate base"></div>
  <div class="big speed">{car.speed ?? 0}<small>{texts[units]}</small></div>
  {@render amount(54, "fuel", car.fuel)}
  <Signs list={list.left} size={16} style="left:calc(20 * var(--u));top:calc(44 * var(--u));height:calc(78 * var(--u));width:calc(18 * var(--u));flex-direction:column;align-items:center" />
  {#if gear !== ""}
    <div class="gears"><span>{before}</span><b class:hot>{gear}</b><span>{after}</span></div>
  {:else if car.kind === "boat"}
    <div class="gears one"><b>{car.heading ?? 0}<small>{wind(car.heading, texts)}</small></b></div>
  {:else if car.kind === "plane"}
    <div class="gears one"><b>{(car.height || 0).toLocaleString("en-US")}<small>{units === "mph" ? texts.feet : texts.metres}</small></b></div>
  {/if}
  {@render amount(410, "engine", car.body)}
  <Signs
    list={list.right}
    size={16}
    style="left:calc(582 * var(--u));top:calc(44 * var(--u));height:calc(78 * var(--u));width:calc(18 * var(--u));flex-direction:column;align-items:center;gap:calc({list.right.length > 3 ? 4 : 8} * var(--u))"
  />
  <Medal x={310} y={82} r={78}>
    {#snippet art()}
      <defs>
        <clipPath id="left-half"><rect x="27" y="42" width="51" height="68" /></clipPath>
      </defs>
      <Sweep id="middle-revs" center={78} radius={63} from={FROM} sweep={SWEEP} share={part(car.rpm, 8)} width={15} color={hot && DANGER} />
      <Ticks center={78} radius={71} from={FROM} sweep={SWEEP} top={8} step={1} small={1} inset={8} size={10.5} hot={limits.revs} reached={car.rpm} lines={false} />
      <circle class="hole-face" cx="78" cy="78" r="52" stroke="rgba(255,255,255,.14)" />
      {#if car.kind === "car"}
        <image href={car_} x="27" y="42" width="102" height="68" />
        <image class="stop" class:on={car.brake} href={braking} x="27" y="42" width="102" height="68" />
        {#if left}<image class="blink" href={turning} x="27" y="42" width="102" height="68" clip-path="url(#left-half)" />{/if}
        {#if right}
          <g transform="translate(156.6 0) scale(-1 1)"><image class="blink" href={turning} x="27" y="42" width="102" height="68" clip-path="url(#left-half)" /></g>
        {/if}
        <rect x="69.8" y="90.9" width="17" height="4" rx=".6" fill="#c3c8ce" />
        {#each car.tyres || [] as value, i (i)}
          <Tyre x={TYRES[i][0]} y={TYRES[i][1]} width={5} height={14} round={2} {value} {limits} />
        {/each}
      {:else}
        <svg x="30" y="30" width="96" height="96" viewBox="0 0 116 116"><Figure {car} {texts} {limits} {units} numbers={false} /></svg>
      {/if}
    {/snippet}
  </Medal>
  {#if features.signals && (car.kind === "car" || car.kind === "bike")}
    {@render arrow(212, left, true)}
    {@render arrow(390, right, false)}
  {/if}
  {#if flat}
    <div class="flat" transition:rise={{ far: 6 }}><span class="plate"><Icon name="tyre" size={16} />{flat}</span></div>
  {/if}
</div>

<style>
  .middle {
    --u: calc(var(--p) * var(--scale) * var(--middle-scale) * 0.88);
    position: absolute;
    left: 50%;
    bottom: calc(var(--middle-bottom) * var(--p));
    width: calc(620 * var(--u));
    height: calc(160 * var(--u));
    margin-left: calc(-310 * var(--u));
  }
  .base {
    position: absolute;
    left: 0;
    top: calc(36 * var(--u));
    width: 100%;
    height: calc(94 * var(--u));
    border-radius: calc(18 * var(--u));
  }
  .speed {
    left: calc(54 * var(--u));
    right: auto;
    top: calc(46 * var(--u));
    font-size: calc(46 * var(--u));
    line-height: calc(50 * var(--u));
    text-align: left;
    white-space: nowrap;
  }
  small {
    margin-left: calc(7 * var(--u));
    font-size: calc(13 * var(--u));
    font-weight: 500;
    letter-spacing: 0;
    color: var(--quiet);
  }
  .amount {
    position: absolute;
    top: calc(103 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    width: calc(156 * var(--u));
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: calc(14 * var(--u));
    transition: color var(--dur) var(--ease);
  }
  .amount .bar {
    flex: 1;
    height: calc(5 * var(--u));
  }
  .amount span {
    width: calc(30 * var(--u));
    text-align: right;
  }
  .gears {
    position: absolute;
    left: calc(410 * var(--u));
    top: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    width: calc(156 * var(--u));
    height: calc(50 * var(--u));
    font-size: calc(20 * var(--u));
    font-weight: 600;
    color: rgba(226, 236, 250, 0.3);
  }
  .gears.one {
    justify-content: center;
  }
  .gears span {
    width: calc(28 * var(--u));
    text-align: center;
  }
  .gears b {
    font-size: calc(46 * var(--u));
    font-weight: 600;
    line-height: calc(50 * var(--u));
    white-space: nowrap;
    color: #ffffff;
    text-shadow: 0 0 calc(14 * var(--u)) rgba(255, 255, 255, 0.28);
    transition: color var(--dur) var(--ease);
  }
  .gears.one b {
    font-size: calc(36 * var(--u));
  }
  .gears b.hot {
    color: rgb(var(--red-rgb));
  }
  .arrow {
    position: absolute;
    top: calc(46 * var(--u));
    width: calc(18 * var(--u));
    height: calc(16 * var(--u));
    fill: rgba(255, 255, 255, 0.13);
  }
  .arrow.on {
    fill: rgb(var(--good-rgb));
  }
  .stop {
    opacity: 0;
    transition: opacity 100ms linear;
  }
  .stop.on {
    opacity: 1;
  }
  .flat {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(-40 * var(--u));
    display: flex;
    justify-content: center;
  }
  .flat span {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: calc(6 * var(--u)) calc(13 * var(--u));
    border-radius: calc(9 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: calc(18 * var(--u));
    white-space: nowrap;
    color: #ff9a9a;
  }
</style>
