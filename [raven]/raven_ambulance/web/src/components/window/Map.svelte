<script>
  import { onMount } from "svelte";
  import Sign from "./Sign.svelte";
  import { LAKE, LAND, RIVERS, ROADS, middles, path } from "../../lib/land.js";
  import { fill, num } from "../../lib/format.js";
  import { above, beside, readable, short } from "../../lib/labels.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";

  let { list, board, setup, config, chosen, onpick } = $props();

  // Pixels of the design. What is between the two columns is the middle, the whole map fits in there
  const WIDE = 1448;
  const LEFT = 418;
  const RIGHT = 346;
  const LEAST = 0.066;
  const MOST = 0.75;
  const START = { x: 380, y: 1760, z: LEAST };

  const land = path(LAND, true);
  const lake = path(LAKE, true);
  const rivers = RIVERS.map((points) => path(points));
  const roads = ROADS.map((group) => group.map((points) => path(points)).join(""));

  const L = $derived(config.locale);
  const zones = $derived(setup.zones ?? []);
  const spots = $derived(middles(zones));
  // The dearest zone is the brightest
  const prices = $derived([...new Set(zones.map((zone) => zone.price))].sort((a, b) => a - b));
  const shade = (zone) => 0.05 + (0.17 * (prices.indexOf(zone.price) + 1)) / prices.length;

  let pane;
  let wide = $state(WIDE);
  let high = $state(784);
  let view = $state.raw(START);
  let broken = $state(false);
  let hovered = $state(null);
  let grip = null;
  let frame = 0;
  let goal = START;

  const unit = $derived(wide / WIDE);
  const middle = (LEFT + WIDE - RIGHT) / 2;
  const shift = $derived({ x: middle * unit - view.x * view.z * unit, y: high / 2 + view.y * view.z * unit, z: view.z * unit });

  const hold = (next) => ({ x: Math.max(-3400, Math.min(4100, next.x)), y: Math.max(-3600, Math.min(7100, next.y)), z: Math.max(LEAST, Math.min(MOST, next.z)) });

  function go(next, ms = 250) {
    goal = hold(next);
    cancelAnimationFrame(frame);
    if (reduced()) {
      view = goal;
      return;
    }
    const from = view;
    const to = goal;
    const start = performance.now();
    const step = (now) => {
      const part = glideOut(Math.min(1, (now - start) / ms));
      view = { x: from.x + (to.x - from.x) * part, y: from.y + (to.y - from.y) * part, z: from.z + (to.z - from.z) * part };
      if (part < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  }

  const near = (part) => go({ ...goal, z: goal.z * part });

  // Only moves when the case is not in the middle already
  export function show(entry) {
    const x = (entry.x - goal.x) * goal.z;
    const y = (entry.y - goal.y) * goal.z;
    if (Math.abs(x) > (WIDE - LEFT - RIGHT) / 2 - 60 || Math.abs(y) > high / unit / 2 - 70) go({ ...goal, x: entry.x, y: entry.y }, 400);
  }

  function wheel(e) {
    e.preventDefault();
    const box = pane.getBoundingClientRect();
    const scale = box.width / wide;
    const x = (e.clientX - box.left) / scale / unit - middle;
    const y = (e.clientY - box.top) / scale / unit - high / unit / 2;
    const z = Math.max(LEAST, Math.min(MOST, goal.z * Math.exp(-e.deltaY * 0.0022)));
    go({ x: goal.x + x / goal.z - x / z, y: goal.y - y / goal.z + y / z, z });
  }

  function press(e) {
    if (e.button !== 0) return;
    cancelAnimationFrame(frame);
    goal = view;
    grip = { x: e.clientX, y: e.clientY, from: view, far: false, ratio: pane.getBoundingClientRect().width / wide };
  }

  function drag(e) {
    if (!grip) return;
    const x = (e.clientX - grip.x) / grip.ratio;
    const y = (e.clientY - grip.y) / grip.ratio;
    if (!grip.far && Math.hypot(x, y) < 4) return;
    if (!grip.far) pane.setPointerCapture(e.pointerId);
    grip.far = true;
    const part = grip.from.z * unit;
    view = goal = hold({ x: grip.from.x - x / part, y: grip.from.y + y / part, z: grip.from.z });
  }

  const drop = () => (grip = null);

  onMount(() => {
    pane.addEventListener("wheel", wheel, { passive: false });
    return () => {
      pane.removeEventListener("wheel", wheel);
      cancelAnimationFrame(frame);
    };
  });

  const medics = $derived([...board.medics.values()].filter((medic) => board.moves.has(medic.id)).map((medic) => ({ ...medic, ...board.moves.get(medic.id), me: medic.id === board.me.id })));
  const own = $derived(medics.find((medic) => medic.me));
  const others = $derived(medics.filter((medic) => !medic.me));
  // What is drawn last is on top
  const pins = $derived([...list.filter((entry) => entry.n !== chosen), ...list.filter((entry) => entry.n === chosen)]);
  const ways = $derived(medics.map((medic) => ({ medic, goes: medic.case === undefined ? null : board.cases.get(medic.case) })).filter((way) => way.goes));
  const inZone = $derived(zones.map((_, i) => list.filter((entry) => entry.zone === i + 1 && !entry.crew.length).length));
  const picture = $derived(!broken && setup.picture);
  const under = (zone, i) => config.currency + num(zone.price) + (inZone[i] ? `, ${fill(L.waiting_n, { n: inZone[i] })}` : "");

  // Moving the map does not change what covers what, only its size does
  const names = $derived.by(() => {
    const { z } = view;
    const at = (place) => ({ x: place.x * z, y: -place.y * z });
    const pins = list.map((entry) => ({ entry, at: at(entry), r: 11 }));
    const arrows = medics.map((medic) => ({ medic, at: at(medic), r: 9 }));
    const first = ({ entry }) => (entry.n === chosen ? 0 : entry.state === "mine" ? 1 : entry.crew.length ? 3 : 2);
    return readable(
      [...pins, ...arrows],
      [
        ...arrows.filter(({ medic }) => medic.me).map((pin) => ({ key: "me", at: pin.at, box: beside(pin.at, L.you) })),
        ...pins.sort((a, b) => first(a) - first(b)).map((pin) => ({ key: `n${pin.entry.n}`, at: pin.at, box: above(pin.at, short(pin.entry.name)), always: pin.entry.n === chosen })),
        ...arrows.filter(({ medic }) => !medic.me).map((pin) => ({ key: `m${pin.medic.id}`, at: pin.at, box: beside(pin.at, short(pin.medic.name)) })),
      ],
      zones.map((zone, i) => ({ key: i, lines: [zone.label, under(zone, i)], spots: (spots[i] ?? []).slice(0, 60).map(at) })),
    );
  });
</script>

{#snippet arrow(medic)}
  <g class="mover" style="transform:translate({medic.x}px,{-medic.y}px)">
    <g class="still medic" class:me={medic.me}>
      <path style="transform:rotate({medic.turn}deg)" d="M0 -10L8 8L0 4L-8 8Z" />
      <text class="who" class:shown={names.shown.has(medic.me ? "me" : `m${medic.id}`)} x="14" y="5">{medic.me ? L.you : short(medic.name)}</text>
    </g>
  </g>
{/snippet}

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="map" bind:this={pane} bind:clientWidth={wide} bind:clientHeight={high} onpointerdown={press} onpointermove={drag} onpointerup={drop} onpointercancel={drop} class:held={grip?.far}>
  <svg width="100%" height="100%">
    <defs><clipPath id="land"><path d={land} /></clipPath></defs>
    <g transform="translate({shift.x} {shift.y}) scale({shift.z})" style="--k:{1 / view.z}">
      {#if picture}
        <image href={picture.url} x={picture.west} y={-picture.north} width={picture.east - picture.west} height={picture.north - picture.south} preserveAspectRatio="none" onerror={() => (broken = true)} />
      {:else}
        <path class="land" d={land} />
      {/if}
      <g clip-path="url(#land)">
        {#each [...zones].reverse() as zone (zone.label)}
          {#each zone.areas || [] as [west, south, east, north], i (i)}
            <rect class="zone" x={west} y={-north} width={east - west} height={north - south} style="fill-opacity:{shade(zone)}" />
          {/each}
        {/each}
        {#if !picture}
          <path class="water" d={lake} />
          {#each rivers as river, i (i)}<path class="river" d={river} />{/each}
          <path class="road thin" d={roads[1]} />
          <path class="road" d={roads[0]} />
        {/if}
      </g>

      {#each zones as zone, i (zone.label)}
        {#each names.spots.has(i) ? [spots[i][names.spots.get(i)]] : [] as spot (`${spot.x} ${spot.y}`)}
          <g transform="translate({spot.x} {-spot.y})" in:dissolve out:dissolve={{ duration: 120 }}>
            <g class="still name"><text y="-4">{zone.label}</text><text class="under" y="17">{under(zone, i)}</text></g>
          </g>
        {/each}
      {/each}

      {#each ways as { medic, goes } (medic.id)}
        <path class="way" class:mine={medic.me} style='d:path("M{medic.x} {-medic.y}L{goes.x} {-goes.y}")' />
      {/each}

      {#each others as medic (medic.id)}{@render arrow(medic)}{/each}

      {#each pins as entry (entry.n)}
        <!-- svelte-ignore a11y_click_events_have_key_events -->
        <g class="mover" style="transform:translate({entry.x}px,{-entry.y}px)" onclick={() => !grip?.far && onpick(entry)} onpointerenter={() => (hovered = entry.n)} onpointerleave={() => (hovered = null)}>
          <g class="still pin {entry.crew.length ? 'has' : 'waits'}" class:chosen={entry.n === chosen}>
            <circle class="halo wide" r="26" /><circle class="halo" r="17" />
            <circle class="dot" r="11" />
            {#if entry.count > 1}<text class="count" y="5">{entry.count}</text>{:else}<path d="M-4.500 0h9M0 -4.500v9" />{/if}
            <text class="who" class:shown={entry.n === hovered || names.shown.has(`n${entry.n}`)} y="-19">{short(entry.name)}</text>
          </g>
        </g>
      {/each}
      {#if own}{@render arrow(own)}{/if}
    </g>
  </svg>

  <div class="legend">
    <span><i style="background:var(--warn)"></i>{L.legend_waiting}</span><span><i style="background:var(--ok)"></i>{L.legend_taken}</span><span><i style="background:var(--medic)"></i>{L.legend_medic}</span>
  </div>
  <div class="tools">
    <button type="button" class="act square" onclick={() => near(1.6)} aria-label={L.zoom_in}><Sign name="plus" /></button>
    <button type="button" class="act square" onclick={() => near(1 / 1.6)} aria-label={L.zoom_out}><Sign name="minus" /></button>
    <button type="button" class="act square" onclick={() => go(START, 400)} aria-label={L.whole_map}><Sign name="all" /></button>
  </div>
</div>

<style>
  .map {
    position: absolute;
    inset: 0;
    overflow: hidden;
    background: radial-gradient(48% 74% at 51% 50%, rgba(24, 62, 92, 0.5), transparent), var(--water);
    cursor: grab;
    touch-action: none;
  }
  .held {
    cursor: grabbing;
  }
  svg {
    display: block;
  }
  path,
  rect,
  circle {
    vector-effect: non-scaling-stroke;
  }
  .land {
    fill: var(--land);
    stroke: rgba(160, 190, 225, 0.32);
    stroke-width: 1.5px;
  }
  .zone {
    fill: var(--accent);
    stroke: rgba(170, 205, 240, 0.3);
    stroke-dasharray: 3 5;
  }
  .water {
    fill: var(--water);
    stroke: rgba(160, 190, 225, 0.26);
  }
  .river,
  .road {
    fill: none;
    stroke-linejoin: round;
    stroke-linecap: round;
  }
  .river {
    stroke: var(--water);
    stroke-width: 3px;
  }
  .road {
    stroke: rgba(190, 205, 228, 0.25);
    stroke-width: 2.4px;
  }
  .road.thin {
    stroke: rgba(190, 205, 228, 0.15);
    stroke-width: 1.4px;
  }
  .still {
    transform: scale(var(--k));
  }
  .mover {
    transition: transform 1900ms linear;
  }
  text {
    font: 600 14px var(--font-head);
    fill: #fff;
    stroke: #0e1420;
    stroke-width: 4px;
    paint-order: stroke;
  }
  .name {
    text-anchor: middle;
    pointer-events: none;
  }
  .name text {
    font-size: 16px;
    fill: rgba(255, 255, 255, 0.72);
    stroke: rgba(20, 28, 42, 0.75);
  }
  .name .under {
    font-size: 13.5px;
    font-weight: 500;
    fill: rgba(255, 255, 255, 0.58);
  }
  .way {
    fill: none;
    stroke: var(--medic);
    stroke-width: 1.6px;
    stroke-dasharray: 5 6;
    opacity: 0.55;
    transition: d 1900ms linear;
  }
  .way.mine {
    stroke: #fff;
  }
  .medic {
    pointer-events: none;
  }
  .medic path {
    fill: var(--medic);
    stroke: #0b0e14;
    stroke-width: 2.5px;
    paint-order: stroke;
    transition: transform 600ms var(--ease);
  }
  .medic text {
    font-size: 13.5px;
    font-weight: 500;
    fill: #a9dcf7;
  }
  .medic.me path,
  .medic.me text {
    fill: #fff;
  }
  .pin {
    --tone: var(--warn);
    text-anchor: middle;
    cursor: pointer;
  }
  .pin.has {
    --tone: var(--ok);
  }
  .dot,
  .halo {
    fill: var(--tone);
    transition: fill 250ms var(--ease), opacity 250ms var(--ease), transform 250ms var(--ease);
  }
  .dot {
    stroke: #0b0e14;
    stroke-width: 3px;
    paint-order: stroke;
  }
  .halo {
    opacity: 0;
    transform: scale(0.6);
  }
  .pin:hover .halo.wide,
  .chosen .halo.wide {
    opacity: 0.18;
    transform: scale(1);
  }
  .chosen .halo {
    opacity: 0.3;
    transform: scale(1);
  }
  .pin path {
    stroke: #0b0e14;
    stroke-width: 2.6px;
  }
  .pin .count {
    fill: #0b0e14;
    stroke: none;
  }
  .who {
    opacity: 0;
    transition: opacity 250ms var(--ease);
  }
  .who.shown {
    opacity: 1;
  }
  .legend {
    position: absolute;
    left: calc(424 * var(--u));
    bottom: calc(24 * var(--u));
    display: flex;
    gap: calc(18 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
    pointer-events: none;
  }
  .legend i {
    display: inline-block;
    width: calc(9 * var(--u));
    height: calc(9 * var(--u));
    margin-right: calc(7 * var(--u));
    border-radius: 50%;
  }
  .tools {
    position: absolute;
    right: calc(352 * var(--u));
    bottom: calc(20 * var(--u));
    display: grid;
    gap: calc(6 * var(--u));
  }
  .tools .act {
    background: #232a3a;
  }
  .tools .act:hover {
    background-color: #2d3548;
  }
</style>
