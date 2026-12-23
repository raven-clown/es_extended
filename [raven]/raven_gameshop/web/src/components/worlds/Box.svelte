<script>
  import { onMount } from "svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Loot from "../Loot.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import Tile from "../Tile.svelte";
  import { isBig, toneOf } from "../../lib/state.svelte.js";
  import { goods, rows, secret, won } from "../../lib/game.svelte.js";
  import { reduced } from "../../lib/motion.js";
  import { GLIDE, SWAY } from "../../lib/play.js";

  let { set } = $props();

  let whole = $state();
  let lid = $state();
  let light = $state();
  let tone = $state("var(--accent)");
  let open = $state(false);
  let turn = $state(0);
  let over = $state(null);
  let held = null;

  const all = $derived(goods());
  const haul = $derived(rows());
  const ring = $derived(won() ? haul.map((row, i) => ({ id: `w${i}`, prize: row.prize, row, big: isBig(row.prize), tone: toneOf(row.prize) })) : secret() ? [] : all);
  const wide = $derived(360 / Math.max(1, ring.length));
  const few = $derived(won() && ring.length <= 5);

  function place(i) {
    if (few) {
      const x = (i - (ring.length - 1) / 2) * 232;
      const y = -262 + Math.abs(i - (ring.length - 1) / 2) ** 2 * 26;
      return `--x:${x};--y:${y};--k:1;--dim:1;z-index:5`;
    }
    const a = ((i * wide + turn) * Math.PI) / 180;
    const near = (Math.cos(a) + 1) / 2;
    return `--x:${(Math.sin(a) * 640).toFixed(1)};--y:${(-330 + near * 500).toFixed(1)};--k:${(0.72 + near * 0.28).toFixed(3)};--dim:${(0.78 + near * 0.22).toFixed(3)};z-index:${near > 0.5 ? 6 : 1}`;
  }

  onMount(() => {
    let frame = 0;
    let last = performance.now();
    const go = (now) => {
      const by = Math.min(60, now - last);
      last = now;
      if (!held && over === null && !few && !reduced()) turn = (turn + by * (open ? 0.05 : 0.009)) % 360;
      frame = requestAnimationFrame(go);
    };
    frame = requestAnimationFrame(go);
    return () => cancelAnimationFrame(frame);
  });

  function drag(e) {
    if (!held) return;
    turn = held.turn + ((e.clientX - held.x) / window.innerWidth) * 170;
  }

  export async function play({ row, run, sound }) {
    tone = toneOf(row.prize);
    whole.style.transform = "";
    if (lid) lid.style.transform = "";
    light.style.opacity = "0";
    open = true;
    for (let i = 0; i < 2; i++) {
      sound("tick");
      await run.move(whole, [{ transform: "rotate(0deg)" }, { transform: "rotate(-2.5deg)" }, { transform: "rotate(2.5deg)" }, { transform: "rotate(0deg)" }], { duration: 420, easing: SWAY });
    }
    sound("flip");
    run.move(light, [{ opacity: 0, transform: "scaleY(0.2)" }, { opacity: 0.75, transform: "scaleY(1)" }], { duration: 750 });
    await run.move(lid, [{ transform: "translate(0px, 0px) rotate(0deg)" }, { transform: "translate(180px, 120px) rotate(38deg)" }], { duration: 640, easing: GLIDE });
    open = false;
  }

  export function reset() {
    if (lid) lid.style.transform = "";
    light.style.opacity = "0";
    tone = "var(--accent)";
  }
</script>

<svelte:window onpointermove={drag} onpointerup={() => (held = null)} />

<div class="box" class:open class:few role="presentation" style="--tone:{tone}" onpointerdown={(e) => (held = { x: e.clientX, turn })} onwheel={(e) => (turn += e.deltaY * 0.06)}>
  <div class="heart">
    <span class="light" bind:this={light}></span>
    <div class="whole" bind:this={whole}>
      {#if set.image}
        <img src={set.image} alt="" draggable="false" />
      {:else}
        <svg viewBox="0 0 400 380" aria-hidden="true">
          <defs>
            <linearGradient id="bx-side" x1="0" x2="1"><stop offset="0" stop-color="#1c2436" /><stop offset="0.42" stop-color="#303c57" /><stop offset="1" stop-color="#121826" /></linearGradient>
            <linearGradient id="bx-lid" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#46557a" /><stop offset="1" stop-color="#26304a" /></linearGradient>
            <linearGradient id="bx-band" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fcaff" /><stop offset="1" stop-color="#0788c6" /></linearGradient>
          </defs>
          <path d="M64 168h272l-14 170a16 16 0 0 1-16 14H94a16 16 0 0 1-16-14z" fill="url(#bx-side)" />
          <path d="M64 168h272l-2 22H66z" fill="#000" opacity="0.4" />
          <path d="M178 168h44v184h-44z" fill="url(#bx-band)" />
          <path d="M178 168h44v22h-44z" fill="#000" opacity="0.35" />
          <g class="lid" bind:this={lid}>
            <rect x="48" y="112" width="304" height="60" rx="10" fill="url(#bx-lid)" />
            <rect x="58" y="112" width="284" height="2" fill="#fff" opacity="0.3" />
            <rect x="174" y="112" width="52" height="60" fill="url(#bx-band)" />
            <path d="M200 112c-20-52-76-66-88-40-10 24 34 40 88 40zM200 112c20-52 76-66 88-40 10 24-34 40-88 40z" fill="none" stroke="#0aaffb" stroke-width="13" stroke-linejoin="round" />
            <circle cx="200" cy="108" r="13" fill="#7fd8ff" />
          </g>
        </svg>
      {/if}
    </div>
    {#each ring as g, i (g.id)}
      <div class="float" class:big={g.big} style="{place(i)};--own:{g.tone}" role="presentation" onpointerenter={() => (over = g.id)} onpointerleave={() => (over = null)}>
        {#if g.big}<span class="glow"></span>{/if}
        {#if g.row}<Loot row={g.row} size={few ? 200 : 160} />
        {:else}<Tile prize={g.prize} size={160} tall={1.12} amount={g.amount} corner={g.chance} note={g.note} gone={g.gone} lock={g} />{/if}
      </div>
    {/each}
  </div>

  <div class="low air">
    <Head {set} />
    <Tabs />
    <Cost />
    <Count />
    <Pledge />
    <Go size={52} wide={190} />
    <Close />
  </div>
  <div class="say air"><Say /></div>
</div>

<style>
  .box {
    cursor: grab;
  }
  .heart {
    position: absolute;
    left: 50%;
    top: calc(50% - 70 * var(--u));
  }
  .whole {
    position: absolute;
    z-index: 3;
    left: calc(-175 * var(--u));
    top: calc(-190 * var(--u));
    width: calc(350 * var(--u));
    pointer-events: none;
  }
  .whole svg,
  .whole img {
    display: block;
    width: 100%;
    overflow: visible;
  }
  .lid {
    transform-box: view-box;
    transform-origin: 340px 160px;
  }
  .light {
    position: absolute;
    z-index: 2;
    left: calc(-330 * var(--u));
    top: calc(-520 * var(--u));
    width: calc(660 * var(--u));
    height: calc(520 * var(--u));
    background: linear-gradient(0deg, var(--tone), transparent);
    clip-path: polygon(0 0, 100% 0, 66% 100%, 34% 100%);
    transform-origin: 50% 100%;
    opacity: 0;
    pointer-events: none;
  }
  .float {
    position: absolute;
    left: calc(-80 * var(--u));
    top: calc(-90 * var(--u));
    transform: translate3d(calc(var(--x) * var(--u)), calc(var(--y) * var(--u)), 0) scale(var(--k));
    opacity: var(--dim);
  }
  .few .float {
    left: calc(-100 * var(--u));
    animation: rise 640ms var(--ease) both;
  }
  @keyframes rise {
    from {
      transform: translate3d(0, 0, 0) scale(0.2);
      opacity: 0;
    }
  }
  .open .float {
    opacity: calc(var(--dim) * 0.7);
  }
  .glow {
    position: absolute;
    inset: -60%;
    background: radial-gradient(closest-side, var(--own), transparent);
    opacity: 0.6;
    pointer-events: none;
  }
  .float > :global(.tile) {
    position: relative;
  }
  .low :global(.head) {
    width: max-content;
    max-width: calc(330 * var(--u));
  }
  .low {
    position: absolute;
    left: 50%;
    bottom: calc(72 * var(--u));
    z-index: 8;
    display: flex;
    align-items: center;
    gap: calc(30 * var(--u));
    transform: translateX(-50%);
  }
  .say {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(36 * var(--u));
    text-align: center;
  }
</style>
