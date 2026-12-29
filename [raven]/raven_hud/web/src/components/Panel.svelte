<script>
  import { grow } from "../lib/motion.js";
  import { fetchNui } from "../lib/nui.js";
  import { has, seatRows, tyreTone } from "../lib/view.js";
  import top from "../pic/top.webp";
  import Icon from "./Icon.svelte";
  import Key from "./Key.svelte";
  import Spot from "./Spot.svelte";
  import Tyre from "./Tyre.svelte";

  let { panel, car, texts, features, limits, mode } = $props();

  const ACTION = { door: 1, window: 2, hood: 3, trunk: 4, seat: 5, engine: 6, hazard: 7 };
  const HOOD = 4;
  const TRUNK = 5;
  // Left or right of the car, how far down its button is, and where its hinge is
  const DOORS = [
    { x: 26, y: 208, side: -1, hinge: 179, long: 92 },
    { x: 396, y: 208, side: 1, hinge: 179, long: 92 },
    { x: 26, y: 304, side: -1, hinge: 275, long: 80 },
    { x: 396, y: 304, side: 1, hinge: 275, long: 80 },
  ];
  const TYRES = [
    { side: -1, y: 113.6 },
    { side: 1, y: 113.6 },
    { side: -1, y: 406 },
    { side: 1, y: 406 },
  ];
  const middle = 232;

  const can = $derived(features.panel);
  // The four buttons next to the doors work the windows as long as this is on
  let glass = $state(false);
  const sides = $derived(glass ? "window" : "door");
  const usual = $derived(can.doors ? "door" : "window");
  $effect(() => {
    if (!can.doors && can.windows) glass = true;
  });
  const seats = $derived(seatRows(panel.seats));
  const note = $derived([panel.engine ? texts.engine_on : texts.engine_off, features.dials?.lock ? (car.lock ? texts.locked : texts.unlocked) : ""].filter(Boolean).join(", "));

  const use = (action, index = 0) => fetchNui("use", { action: ACTION[action], index });

  function key(event) {
    if (event.key === "Escape") fetchNui("close");
  }
</script>

<svelte:window onkeydown={key} />

<div class="panel r-win r-lit {mode}" in:grow={{ duration: 250 }} out:grow={{ duration: 150 }}>
  <div class="r-head head">
    <i class="r-disc" style="--size:42"><Icon name="door" size={24} /></i>
    <div>
      <h2><span class="r-blue">{panel.plate}</span> {panel.name}</h2>
      <p>{note}</p>
    </div>
  </div>
  <button class="r-pill esc" onclick={() => fetchNui("close")}>Esc</button>

  <div class="r-well bay">
    <img src={top} alt="" />
    <svg viewBox="0 0 464 524">
      <defs>
        <linearGradient id="slab"><stop stop-color="#7f8da3" /><stop offset="1" stop-color="#252c37" /></linearGradient>
      </defs>
      <g transform="translate(107 12) scale(.5208)">
        <path class="lid" class:open={has(car.doors, HOOD)} d="M155 74H325V84H364L375 192Q370 201 358 201H122Q110 201 105 192L114 84H155Z" />
        <path class="lid" class:open={has(car.doors, TRUNK)} d="M113 890H366V932H113Z" />
      </g>
      {#each DOORS as door, i (i)}
        {#if has(panel.there, i)}
          <g transform="translate({middle + door.side * 95.4} {door.hinge})">
            <rect class="slab" class:open={has(car.doors, i)} style="--turn:{door.side * -56}deg" x="-5" y="0" width="10" height={door.long} rx="4" fill="url(#slab)" />
          </g>
        {/if}
      {/each}
      {#each car.tyres || [] as value, i (i)}
        <Tyre x={middle + TYRES[i].side * 116.6 - 5} y={TYRES[i].y - 23} width={10} height={46} round={4} {value} {limits} glow={8} />
        <text x={middle + TYRES[i].side * 131.6} y={TYRES[i].y + 5} text-anchor={TYRES[i].side < 0 ? "end" : "start"} style="fill:{value < limits.tyres ? tyreTone(value, limits) : '#dbe3ef'}">{value > 0 ? `${value}%` : texts.flat}</text>
      {/each}
    </svg>

    {#if can.hood && has(panel.there, HOOD)}
      <Spot x={211} y={66} sign="hood" name="hood" lit={has(car.doors, HOOD)} off={!panel.driver} press={() => use("hood")} />
    {/if}
    {#if can.trunk && has(panel.there, TRUNK)}
      <Spot x={211} y={440} sign="trunk" name="trunk" lit={has(car.doors, TRUNK)} off={!panel.driver} press={() => use("trunk")} />
    {/if}
    {#if can.doors || can.windows}
      {#each DOORS as door, i (i)}
        {#if has(panel.there, i)}
          <Spot x={door.x} y={door.y} sign={sides} name="{sides} {i + 1}" lit={has(glass ? panel.windows : car.doors, i)} off={!has(panel.usable, i)} press={() => use(sides, i)} />
        {/if}
      {/each}
    {/if}
    {#if can.seats}
      {#each seats as seat (seat.index)}
        <Spot
          x={(seat.right ? 240 : 184) + (seat.small ? 2 : 0)}
          y={226 + seat.down}
          size={seat.small ? 36 : 40}
          sign={seat.state === 0 ? "swap" : "person"}
          name="seat {seat.index + 2}"
          lit={seat.state === 2}
          off={seat.state === 1}
          press={() => seat.state !== 2 && use("seat", seat.index)}
        />
      {/each}
    {/if}
  </div>

  <div class="keys">
    {#if can.engine}<Key sign="power" lit={panel.engine} off={!panel.driver} press={() => use("engine")}>{texts.engine}</Key>{/if}
    {#if can.windows}<Key sign="window" lit={glass} press={() => (glass = usual === "door" ? !glass : true)}>{texts.windows}</Key>{/if}
    {#if can.hazard}<Key sign="hazard" lit={panel.hazard} off={!panel.driver} press={() => use("hazard")}>{texts.hazard}</Key>{/if}
  </div>
</div>

<style>
  .panel {
    --u: calc(var(--p) * var(--scale) * var(--panel-scale) * 0.86);
    position: absolute;
    width: calc(500 * var(--u));
    height: calc(706 * var(--u));
    transform-origin: 100% 100%;
  }
  .corner {
    right: calc(var(--corner-right) * var(--p) + 294 * var(--p) * var(--scale) * var(--corner-scale));
    bottom: calc((var(--corner-bottom) - 17) * var(--p));
  }
  .middle {
    right: calc(var(--corner-right) * var(--p));
    bottom: calc(var(--corner-bottom) * var(--p));
  }
  .head {
    position: absolute;
    left: calc(28 * var(--u));
    top: calc(24 * var(--u));
    max-width: calc(380 * var(--u));
  }
  .head > div {
    min-width: 0;
  }
  .esc {
    position: absolute;
    right: calc(22 * var(--u));
    top: calc(27 * var(--u));
    height: calc(32 * var(--u));
    font-size: calc(14 * var(--u));
  }
  .bay {
    position: absolute;
    left: calc(18 * var(--u));
    top: calc(88 * var(--u));
    width: calc(464 * var(--u));
    height: calc(524 * var(--u));
    overflow: hidden;
    background:
      radial-gradient(ellipse 62% 46% at 50% 50%, rgba(var(--accent-rgb), 0.42), rgba(var(--accent-rgb), 0.08) 62%, transparent),
      rgba(3, 5, 9, 0.55);
  }
  .bay img {
    position: absolute;
    left: calc(107 * var(--u));
    top: calc(12 * var(--u));
    width: calc(250 * var(--u));
    height: calc(500 * var(--u));
  }
  .bay > svg {
    position: absolute;
    left: 0;
    top: 0;
    width: 100%;
    height: 100%;
  }
  text {
    font-size: 14px;
    font-weight: 600;
  }
  .lid {
    fill: var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .lid.open {
    opacity: 0.82;
  }
  .slab {
    stroke: var(--accent);
    stroke-width: 1.5;
    filter: drop-shadow(0 0 8px rgba(var(--accent-rgb), 0.8));
    opacity: 0;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .slab.open {
    transform: rotate(var(--turn));
    opacity: 1;
  }
  .keys {
    position: absolute;
    left: calc(20 * var(--u));
    right: calc(20 * var(--u));
    top: calc(634 * var(--u));
    display: flex;
    gap: calc(14 * var(--u));
  }
</style>
