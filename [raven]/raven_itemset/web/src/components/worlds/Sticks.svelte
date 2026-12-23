<script>
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import Tile from "../Tile.svelte";
  import { goods, got, moves, rows, secret } from "../../lib/game.svelte.js";
  import { SWAY } from "../../lib/play.js";
  import { sideways } from "../../lib/scroll.js";

  let { set } = $props();

  const FAN = [-15, -11, -7.5, -4, -0.5, 3, 6.5, 10.5, 14.5];
  const RISE = [18, 4, 26, 10, 0, 22, 8, 28, 14];
  const DROP = [26, 84, 8, 62, 40, 96, 18];

  let cup = $state();
  let stick = $state();
  let slip = $state();
  let row = $state.raw(null);

  const all = $derived(goods());
  const half = $derived(Math.ceil(all.length / 2));
  const haul = $derived(rows());
  const read = $derived(haul.length > 1 ? haul.slice(0, 3) : row ? [row] : []);
  const extra = $derived(haul.length > 3 ? haul.slice(3) : []);

  export async function play({ row: next, run, sound }) {
    if (row) await run.move(slip, [{ opacity: 1, transform: "translateY(0px)" }, { opacity: 0, transform: "translateY(-60px)" }], { duration: 220 });
    row = null;
    stick.style.transform = "";
    stick.style.opacity = "1";
    for (let i = 0; i < 3; i++) {
      sound("tick");
      await run.move(cup, [{ transform: "rotate(0deg)" }, { transform: "rotate(-10deg)" }, { transform: "rotate(9deg)" }, { transform: "rotate(0deg)" }], { duration: 520, easing: SWAY });
    }
    await run.move(stick, [{ transform: "translateY(0px)" }, { transform: "translateY(-150px)" }], { duration: 560 });
    sound("flip");
    row = next;
    await Promise.all([
      run.move(stick, [{ transform: "translateY(-150px)", opacity: 1 }, { transform: "translateY(-260px)", opacity: 0 }], { duration: 320 }),
      run.move(slip, [{ opacity: 1, transform: "translateY(-105%)" }, { opacity: 1, transform: "translateY(0px)" }], { duration: 900 }),
    ]);
  }

  export async function reset() {
    row = null;
    slip.style.opacity = "0";
    stick.style.transform = "";
    stick.style.opacity = "1";
  }
</script>


{#snippet tag(g, i)}
  <div class="tag" style="--drop:{DROP[i % DROP.length]};--wait:{i * 45}ms;--sway:{4 + (i % 3)}s">
    <Tile prize={g.prize} size={150} tall={1.16} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} />
  </div>
{/snippet}

<div class="sticks" class:read={!!row}>
  {#if !secret()}
    <div class="side left" use:sideways>{#each all.slice(0, half) as g, i (g.id)}{@render tag(g, i)}{/each}</div>
    <div class="side right" use:sideways>{#each all.slice(half) as g, i (g.id)}{@render tag(g, i + 3)}{/each}</div>
  {/if}

  <div class="title air"><Head {set} center /><Tabs /></div>

  <svg viewBox="0 0 400 480" aria-hidden="true">
    <defs>
      <linearGradient id="st-cup" x1="0" x2="1"><stop offset="0" stop-color="#0a0d14" /><stop offset="0.26" stop-color="#36435e" /><stop offset="0.6" stop-color="#1a2131" /><stop offset="1" stop-color="#07090e" /></linearGradient>
      <linearGradient id="st-edge" x1="0" x2="1"><stop offset="0" stop-color="#033450" /><stop offset="0.3" stop-color="#8fdcff" /><stop offset="0.6" stop-color="#0aaffb" /><stop offset="1" stop-color="#02283e" /></linearGradient>
      <linearGradient id="st-wood" x1="0" x2="1"><stop offset="0" stop-color="#77839b" /><stop offset="0.45" stop-color="#e6ebf4" /><stop offset="1" stop-color="#6b768d" /></linearGradient>
    </defs>
    <g class="cup" bind:this={cup}>
      <ellipse cx="200" cy="236" rx="74" ry="15" fill="#04060a" />
      {#each FAN as tilt, i (i)}
        <g transform="rotate({tilt} 200 440)">
          {#if i === 4}
            <g bind:this={stick}><rect x="193" y="82" width="14" height="250" rx="4" fill="url(#st-wood)" /><rect x="193" y="82" width="14" height="34" rx="4" fill="var(--accent)" /></g>
          {:else}
            <rect x="193" y={96 + RISE[i]} width="14" height="230" rx="4" fill="url(#st-wood)" /><rect x="193" y={96 + RISE[i]} width="14" height="22" rx="4" fill="#2a3448" />
          {/if}
        </g>
      {/each}
      <path d="M126 236c0 9 33 16 74 16s74-7 74-16l-8 208c0 11-29 19-66 19s-66-8-66-19z" fill="url(#st-cup)" />
      <path d="M126 236c0 9 33 16 74 16s74-7 74-16l-.4 7c-3 9-34 15-73.600 15s-70.600-6-73.600-15z" fill="url(#st-edge)" />
      <path d="M133.300 420c8 8 34 14 66.700 14s58.700-6 66.700-14l-.3 6c-8 8-34 14-66.400 14s-58.400-6-66.400-14z" fill="url(#st-edge)" />
    </g>
  </svg>

  <div class="hang">
    <div class="slip" bind:this={slip}>
      {#each read as one, i (i)}
        {@const g = got(one)}
        <section class:tight={read.length > 1} style="--own:{g.tone}">
          {#if !g.blank}<Art prize={one.prize} size={read.length > 1 ? 88 : 190} />{/if}
          <h2>{g.blank ? one.prize.label : g.title}</h2>
          <b class:money={one.prize.kind === "account"}>{g.blank ? g.title : g.amount}</b>
          {#if read.length === 1}<small>{g.rank}</small>{/if}
        </section>
      {/each}
      {#if extra.length}<p>{extra.map((one) => { const g = got(one); return `${g.title} ${g.amount}`; }).join(", ")}</p>{/if}
    </div>
  </div>

  <div class="give air"><Pledge /><Cost /><Count /></div>
  <div class="keys air"><Go size={58} wide={170} /><Say /></div>
  <div class="esc"><Close /></div>
</div>

<style>
  .sticks {
    background: radial-gradient(48% 62% at 50% 84%, rgba(5, 7, 12, 0.86), rgba(5, 7, 12, 0.3) 78%, rgba(5, 7, 12, 0.16));
  }
  .side {
    position: absolute;
    top: 0;
    display: flex;
    align-items: flex-start;
    gap: calc(26 * var(--u));
    max-width: 36vw;
    padding: 0 calc(8 * var(--u)) calc(20 * var(--u));
    overflow-x: auto;
  }
  .left {
    right: calc(50% + 220 * var(--u));
  }
  .right {
    left: calc(50% + 220 * var(--u));
  }
  .tag {
    flex-shrink: 0;
    padding-top: calc((var(--drop) * 1.7 + 70) * var(--u));
    transform-origin: 50% 0;
    background: linear-gradient(rgba(255, 255, 255, 0.35), rgba(255, 255, 255, 0.35)) 50% 0 / calc(1.5 * var(--u)) calc((var(--drop) * 1.7 + 70) * var(--u)) no-repeat;
    animation:
      drop 620ms var(--ease) var(--wait) both,
      sway var(--sway) cubic-bezier(0.45, 0, 0.55, 1) infinite alternate;
    transition: opacity 400ms var(--ease);
  }
  @keyframes drop {
    from {
      margin-top: calc(-420 * var(--u));
    }
  }
  @keyframes sway {
    from {
      transform: rotate(-0.8deg);
    }
    to {
      transform: rotate(0.8deg);
    }
  }
  .read .tag {
    opacity: 0.4;
  }
  .title {
    position: absolute;
    left: 50%;
    top: calc(64 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
  }
  svg {
    position: absolute;
    left: 50%;
    bottom: calc(6 * var(--u));
    height: calc(610 * var(--u));
    transform: translateX(-50%);
    overflow: visible;
  }
  .cup {
    transform-box: view-box;
    transform-origin: 200px 450px;
  }
  .hang {
    position: absolute;
    left: 50%;
    top: 0;
    width: calc(350 * var(--u));
    height: calc(700 * var(--u));
    margin-left: calc(-175 * var(--u));
    overflow: hidden;
    pointer-events: none;
  }
  .slip {
    height: calc(680 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(18 * var(--u));
    padding: calc(30 * var(--u)) calc(26 * var(--u));
    border-radius: 0 0 calc(16 * var(--u)) calc(16 * var(--u));
    background: linear-gradient(180deg, #0b0e16, #141a27);
    box-shadow:
      inset 0 calc(-3 * var(--u)) 0 var(--accent),
      inset 0 0 0 calc(1 * var(--u)) var(--frame-ring);
    text-align: center;
    opacity: 0;
  }
  section {
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.3;
  }
  h2 {
    margin: calc(18 * var(--u)) 0 calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(34 * var(--u));
    font-weight: 600;
  }
  .tight h2 {
    margin: 0;
    font-size: calc(20 * var(--u));
  }
  .slip b {
    font-family: var(--font-head);
    font-size: calc(25 * var(--u));
    font-weight: 600;
  }
  .tight b {
    font-size: calc(17 * var(--u));
  }
  .money {
    color: #8fe6bb;
  }
  .slip small {
    margin-top: calc(10 * var(--u));
    font-size: calc(16 * var(--u));
    color: var(--own);
  }
  .slip p {
    margin: 0;
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .give {
    position: absolute;
    right: calc(50% + 210 * var(--u));
    bottom: calc(70 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: calc(16 * var(--u));
  }
  .keys {
    position: absolute;
    left: calc(50% + 210 * var(--u));
    bottom: calc(70 * var(--u));
    display: flex;
    flex-direction: column-reverse;
    align-items: flex-start;
    gap: calc(12 * var(--u));
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    bottom: calc(80 * var(--u));
  }
</style>
