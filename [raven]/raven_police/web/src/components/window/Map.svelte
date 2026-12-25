<script>
  import { onMount } from "svelte";
  import Sign from "./Sign.svelte";
  import { LAKE, LAND, RIVERS, ROADS, path } from "../../lib/land.js";
  import { around, beside, readable, short } from "../../lib/labels.js";
  import { glideOut, reduced } from "../../lib/motion.js";

  let { list, board, config, chosen, onpick } = $props();

  // Pixels of the design. The left part is under the list, the whole map fits next to it
  const WIDE = 1448;
  const LEFT = 780;
  const HIGH = 784;
  const LEAST = 0.066;
  const MOST = 0.75;
  const START = { x: 380, y: 1760, z: LEAST };

  const land = path(LAND, true);
  const lake = path(LAKE, true);
  const rivers = RIVERS.map((points) => path(points));
  const roads = ROADS.map((group) => group.map((points) => path(points)).join(""));

  const L = $derived(config.locale);

  let pane;
  let wide = $state(WIDE);
  let high = $state(HIGH);
  let view = $state.raw(START);
  let broken = $state(false);
  let grip = null;
  let frame = 0;
  let goal = START;

  const unit = $derived(wide / WIDE);
  const middle = (LEFT + WIDE) / 2;
  const shift = $derived({ x: middle * unit - view.x * view.z * unit, y: high / 2 + view.y * view.z * unit, z: view.z * unit });

  const hold = (next) => ({ x: Math.max(-3400, Math.min(4100, next.x)), y: Math.max(-3600, Math.min(7100, next.y)), z: Math.max(LEAST, Math.min(MOST, next.z)) });

  function go(next, ms = 250) {
    goal = hold(next);
    cancelAnimationFrame(frame);
    if (reduced() || ms === 0) {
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

  // Everything that is open and the own place, for the first look
  export function fit() {
    const own = board.moves.get(board.me.id);
    const places = list.length ? [...list, ...(own ? [own] : [])] : [];
    go(around(places, { wide: WIDE - LEFT - 160, high: HIGH - 200 }, { least: LEAST, most: 0.16, start: START }), 0);
  }

  // Only moves when the case is not in the middle already
  export function show(entry) {
    const x = (entry.x - goal.x) * goal.z;
    const y = (entry.y - goal.y) * goal.z;
    if (Math.abs(x) > (WIDE - LEFT) / 2 - 60 || Math.abs(y) > high / unit / 2 - 70) go({ ...goal, x: entry.x, y: entry.y }, 400);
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

  const officers = $derived([...board.officers.values()].filter((officer) => board.moves.has(officer.id)).map((officer) => ({ ...officer, ...board.moves.get(officer.id), me: officer.id === board.me.id })));
  // What is drawn last is on top
  const arrows = $derived([...officers].sort((a, b) => Number(a.me) - Number(b.me)));
  const pins = $derived([...list].sort((a, b) => Number(a.id === chosen) - Number(b.id === chosen)));
  const ways = $derived(officers.map((officer) => ({ officer, goes: officer.case === undefined ? null : board.cases.get(officer.case) })).filter((way) => way.goes));
  const picture = $derived(!broken && config.picture);

  // Moving the map does not change what covers what, only its size does
  const names = $derived.by(() => {
    const { z } = view;
    const at = (place) => ({ x: place.x * z, y: -place.y * z });
    const own = [...officers].sort((a, b) => Number(b.me) - Number(a.me)).map((officer) => ({ officer, at: at(officer), r: 9 }));
    return readable([...list.map((entry) => ({ at: at(entry), r: 13 })), ...own], own.map((pin) => ({ key: pin.officer.id, at: pin.at, box: beside(pin.at, pin.officer.me ? L.you : short(pin.officer.name)) })));
  });
</script>

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="map" bind:this={pane} bind:clientWidth={wide} bind:clientHeight={high} onpointerdown={press} onpointermove={drag} onpointerup={drop} onpointercancel={drop} class:held={grip?.far}>
  <svg width="100%" height="100%">
    <g transform="translate({shift.x} {shift.y}) scale({shift.z})" style="--k:{1 / view.z}">
      {#if picture}
        <image href={picture.url} x={picture.west} y={-picture.north} width={picture.east - picture.west} height={picture.north - picture.south} preserveAspectRatio="none" onerror={() => (broken = true)} />
      {:else}
        <path class="land" d={land} />
        <path class="water" d={lake} />
        {#each rivers as river, i (i)}<path class="river" d={river} />{/each}
        <path class="road thin" d={roads[1]} />
        <path class="road" d={roads[0]} />
      {/if}

      {#each ways as { officer, goes } (officer.id)}
        <path class="way" class:mine={officer.me} style='d:path("M{officer.x} {-officer.y}L{goes.x} {-goes.y}")' />
      {/each}

      {#each arrows as officer (officer.id)}
        <g class="mover" style="transform:translate({officer.x}px,{-officer.y}px)">
          <g class="still officer" class:me={officer.me}>
            <path style="transform:rotate({officer.turn}deg)" d="M0 -10L8 8L0 4L-8 8Z" />
            <text class="who" class:shown={names.has(officer.id)} x="14" y="5">{officer.me ? L.you : short(officer.name)}</text>
          </g>
        </g>
      {/each}

      {#each pins as entry (entry.id)}
        <!-- svelte-ignore a11y_click_events_have_key_events -->
        <g class="mover" style="transform:translate({entry.x}px,{-entry.y}px)" onclick={() => !grip?.far && onpick(entry)}>
          <g class="still pin {entry.crew.length ? 'has' : 'waits'}" class:chosen={entry.id === chosen}>
            <circle class="halo" r="29" />
            <circle class="dot" r="13" />
            <text y="5">{entry.n}</text>
          </g>
        </g>
      {/each}
    </g>
  </svg>

  <div class="shade"></div>
  <div class="legend">
    <span><i style="background:var(--warn)"></i>{L.legend_waits}</span><span><i style="background:var(--ok)"></i>{L.legend_has}</span>{#if config.officers}<span><i style="background:var(--officer)"></i>{L.legend_officer}</span>{/if}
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
    background: radial-gradient(34% 74% at 78% 60%, rgba(24, 62, 92, 0.42), transparent), var(--water);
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
  circle {
    vector-effect: non-scaling-stroke;
  }
  .land {
    fill: var(--land);
    stroke: rgba(160, 190, 225, 0.32);
    stroke-width: 1.5px;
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
  .way {
    fill: none;
    stroke: var(--officer);
    stroke-width: 1.6px;
    stroke-dasharray: 5 6;
    opacity: 0.55;
    transition: d 1900ms linear;
  }
  .way.mine {
    stroke: #fff;
  }
  .officer {
    pointer-events: none;
  }
  .officer path {
    fill: var(--officer);
    stroke: #0b0e14;
    stroke-width: 2.5px;
    paint-order: stroke;
    transition: transform 600ms var(--ease);
  }
  .officer text {
    font-size: 13.5px;
    font-weight: 500;
    fill: #a9dcf7;
  }
  .officer.me path,
  .officer.me text {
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
    transform: scale(0.5);
  }
  .pin:hover .halo {
    opacity: 0.16;
    transform: scale(1);
  }
  .chosen .halo {
    opacity: 0.28;
    transform: scale(1);
  }
  .pin text {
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
  /* The list stands on it */
  .shade {
    position: absolute;
    inset: 0 auto 0 0;
    width: calc(840 * var(--u));
    background: linear-gradient(90deg, #0f131c calc(100% - 78 * var(--u)), rgba(15, 19, 28, 0));
    pointer-events: none;
  }
  .legend {
    position: absolute;
    right: calc(24 * var(--u));
    bottom: calc(22 * var(--u));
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
    right: calc(18 * var(--u));
    top: calc(18 * var(--u));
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
