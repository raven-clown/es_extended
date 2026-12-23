<script>
  import { onMount, tick } from "svelte";
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Lock from "../Lock.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { t, ui } from "../../lib/state.svelte.js";
  import { goods, got, rows, secret, several } from "../../lib/game.svelte.js";
  import { more } from "../../lib/scroll.js";

  let { set } = $props();

  const COLS = 18;
  const ROWS = 9;
  const ENOUGH = 0.48;

  let sheet = $state();
  let silver = $state();
  let row = $state.raw(null);
  let clear = $state(false);
  let ready = $state(false);
  let last = null;
  let seen = new Set();
  let going = null;

  const face = $derived(row ? got(row) : null);
  const all = $derived(goods().filter((g) => g.prize.kind !== "nothing"));
  const haul = $derived(rows());

  function cover() {
    const dpr = window.devicePixelRatio || 1;
    const w = (silver.width = Math.round(silver.clientWidth * dpr));
    const h = (silver.height = Math.round(silver.clientHeight * dpr));
    const pen = silver.getContext("2d");
    const metal = pen.createLinearGradient(0, 0, w, h);
    for (const [at, color] of [[0, "#2c374d"], [0.28, "#55647f"], [0.5, "#33405a"], [0.76, "#62728f"], [1, "#2a3549"]]) metal.addColorStop(at, color);
    pen.globalCompositeOperation = "source-over";
    pen.fillStyle = metal;
    pen.fillRect(0, 0, w, h);
    pen.strokeStyle = "rgba(255, 255, 255, 0.07)";
    pen.lineWidth = Math.max(1, h / 120);
    for (let x = -h; x < w; x += h / 9) {
      pen.beginPath();
      pen.moveTo(x, h);
      pen.lineTo(x + h, 0);
      pen.stroke();
    }
    pen.fillStyle = "#e8eef8";
    pen.font = `600 ${Math.round(h / 11)}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`;
    pen.textAlign = "center";
    pen.textBaseline = "middle";
    pen.fillText(t("scratch_hint"), w / 2, h / 2);
  }

  onMount(() => {
    cover();
    document.fonts?.ready.then(() => silver && !row && cover());
  });

  function spot(e) {
    const box = silver.getBoundingClientRect();
    return { x: (e.clientX - box.left) / box.width, y: (e.clientY - box.top) / box.height };
  }

  function rub(e) {
    if (!ready) return;
    const { x, y } = spot(e);
    const pen = silver.getContext("2d");
    const { width: w, height: h } = silver;
    const from = last ?? { x, y };
    pen.globalCompositeOperation = "destination-out";
    pen.lineCap = "round";
    pen.lineWidth = h * 0.24;
    pen.beginPath();
    pen.moveTo(from.x * w, from.y * h);
    pen.lineTo(x * w + 0.01, y * h);
    pen.stroke();
    const steps = Math.ceil(Math.hypot((x - from.x) * COLS, (y - from.y) * ROWS)) || 1;
    for (let i = 0; i <= steps; i++) {
      const cx = Math.floor((from.x + ((x - from.x) * i) / steps) * COLS);
      const cy = Math.floor((from.y + ((y - from.y) * i) / steps) * ROWS);
      for (const dy of [-1, 0, 1]) {
        if (cx >= 0 && cx < COLS && cy + dy >= 0 && cy + dy < ROWS) seen.add(cx + (cy + dy) * COLS);
      }
    }
    last = { x, y };
    if (seen.size >= COLS * ROWS * ENOUGH) going.run.release();
  }

  export async function play({ row: next, run, sound }) {
    going = { run };
    if (row) await run.move(sheet, [{ transform: "translate(0px, 0px) rotate(0deg)", opacity: 1 }, { transform: "translate(-160px, 60px) rotate(-9deg)", opacity: 0 }], { duration: 260 });
    row = next;
    clear = false;
    seen = new Set();
    last = null;
    await tick();
    cover();
    sound("flip");
    await run.move(sheet, [{ transform: "translate(180px, 40px) rotate(8deg)", opacity: 0 }, { transform: "translate(0px, 0px) rotate(0deg)", opacity: 1 }], { duration: 460 });
    ready = true;
    ui.holding = true;
    await run.hold();
    ui.holding = false;
    ready = false;
    clear = true;
    await run.wait(350);
  }

  export async function reset() {
    row = null;
    clear = false;
    await tick();
    cover();
  }
</script>

<svelte:window onpointerup={() => (last = null)} />

<div class="scratch">
  <div class="ticket">
    <div class="sheet" bind:this={sheet}>
      <div class="field" class:clear style="--own:{face?.tone ?? 'transparent'}">
        {#if row}
          <div class="prize">
            <Art prize={row.prize} size={210} />
            <span><b class:money={row.prize.kind === "account"}>{face.amount || face.title}</b><small>{face.blank ? face.title : row.prize.label}</small><em>{face.rank}</em></span>
          </div>
        {/if}
        <canvas bind:this={silver} class:ready onpointerdown={rub} onpointermove={(e) => e.buttons && rub(e)}></canvas>
      </div>
    </div>
    <div class="stub">
      <div class="row"><Head {set} about={false} /><Close /></div>
      <Tabs />
      <ul class="scroll" use:more>
        {#if several()}
          {#each haul as one, i (i)}{@const g = got(one)}<li style="--own:{g.tone}"><Art prize={one.prize} size={34} /><b>{g.blank ? g.title : one.prize.label}</b><span>{one.times > 1 ? `x${one.times}` : g.amount}</span></li>{/each}
        {:else if !secret()}
          {#each all as g (g.id)}<li class:gone={g.gone} style="--own:{g.tone}"><Art prize={g.prize} size={34} /><b class:money={g.prize.kind === "account"}>{g.prize.kind === "account" ? g.amount : `${g.prize.label} ${g.amount}`}</b><span>{g.gone ? g.note : g.chance || g.note}</span><Lock {g} size={24} /></li>{/each}
        {/if}
      </ul>
      <Pledge />
      <div class="row"><Cost /><Count width={176} /></div>
      <Say />
      <Go size={54} wide={180} />
    </div>
  </div>
</div>

<style>
  .scratch {
    display: grid;
    place-items: center;
  }
  .ticket {
    display: flex;
    height: calc(540 * var(--u));
    filter: drop-shadow(0 calc(30 * var(--u)) calc(40 * var(--u)) rgba(0, 0, 0, 0.45));
    transform: rotate(-1.6deg);
  }
  .sheet,
  .stub {
    --r: calc(15 * var(--u));
    background: #10141e;
  }
  .sheet {
    width: calc(760 * var(--u));
    padding: calc(22 * var(--u));
    border-radius: calc(18 * var(--u)) 0 0 calc(18 * var(--u));
    -webkit-mask-image: radial-gradient(circle var(--r) at 100% 0, transparent 97%, #000), radial-gradient(circle var(--r) at 100% 100%, transparent 97%, #000);
    -webkit-mask-composite: source-in;
    mask-composite: intersect;
  }
  .stub {
    position: relative;
    width: calc(420 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    padding: calc(24 * var(--u));
    border-radius: 0 calc(18 * var(--u)) calc(18 * var(--u)) 0;
    -webkit-mask-image: radial-gradient(circle var(--r) at 0 0, transparent 97%, #000), radial-gradient(circle var(--r) at 0 100%, transparent 97%, #000);
    -webkit-mask-composite: source-in;
    mask-composite: intersect;
  }
  .stub::before {
    content: "";
    position: absolute;
    left: calc(-1 * var(--u));
    top: calc(26 * var(--u));
    bottom: calc(26 * var(--u));
    border-left: calc(2.5 * var(--u)) dotted rgba(255, 255, 255, 0.32);
  }
  .row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
  }
  .field {
    position: relative;
    height: 100%;
    overflow: hidden;
    border-radius: calc(10 * var(--u));
    background: radial-gradient(70% 90% at 50% 100%, var(--own), transparent 130%), #080a10;
  }
  .prize {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(30 * var(--u));
    background: rgba(8, 10, 16, 0.6);
  }
  .prize span:last-child {
    display: flex;
    flex-direction: column;
    line-height: 1.25;
  }
  .prize b {
    font-family: var(--font-head);
    font-size: calc(54 * var(--u));
    font-weight: 600;
  }
  .prize small {
    font-size: calc(19 * var(--u));
  }
  .prize em {
    font-size: calc(16 * var(--u));
    font-style: normal;
    color: var(--own);
  }
  .money {
    color: #8fe6bb;
  }
  canvas {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    transition: opacity 350ms var(--ease);
    touch-action: none;
  }
  canvas.ready {
    cursor: grab;
  }
  .clear canvas {
    opacity: 0;
    pointer-events: none;
  }
  ul {
    flex: 1;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    margin: 0;
    padding: 0;
    list-style: none;
  }
  li {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    min-height: calc(46 * var(--u));
    padding: 0 calc(4 * var(--u));
    font-size: calc(15 * var(--u));
    box-shadow: inset 0 -1px 0 var(--line);
  }
  li b {
    flex: 1;
    min-width: 0;
    font-weight: 500;
  }
  li span {
    color: var(--own);
  }
  .gone {
    opacity: 0.4;
  }
</style>
