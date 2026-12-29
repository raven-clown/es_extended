<script>
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Lock from "../Lock.svelte";
  import Loot from "../Loot.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { chances, toneOf } from "../../lib/state.svelte.js";
  import { amountOf, segmentsOf } from "../../lib/rules.js";
  import { goods, rows, secret, won } from "../../lib/game.svelte.js";
  import { percent } from "../../lib/format.js";
  import { fadeBlur } from "../../lib/motion.js";
  import { placeOf, SPIN, ticker } from "../../lib/play.js";

  let { set } = $props();

  const parts = $derived(segmentsOf(set.prizes, 10));
  const wide = $derived(360 / parts.length);
  const size = $derived(Math.max(44, Math.min(104, (Math.PI * 2 * 560) / parts.length - 34)));
  const can = $derived(chances());
  const known = $derived(new Map(goods().map((g) => [g.prize.id, g])));
  const hidden = $derived(secret() && !won());
  const haul = $derived(rows());
  const told = $derived(haul.length > 0 && !(haul.length === 1 && haul[0].prize.kind === "nothing"));

  let disc = $state();
  let pin = $state();
  let turn = 0;
  let hit = $state(-1);

  function slice(i, from = 0, to = 100) {
    const point = (deg, r) => `${(r * Math.sin((deg * Math.PI) / 180)).toFixed(3)} ${(-r * Math.cos((deg * Math.PI) / 180)).toFixed(3)}`;
    const a = i * wide;
    const b = a + wide;
    const big = wide > 180 ? 1 : 0;
    return `M${point(a, from)}L${point(a, to)}A${to} ${to} 0 ${big} 1 ${point(b, to)}L${point(b, from)}A${from} ${from} 0 ${big} 0 ${point(a, from)}z`;
  }

  export async function play({ row, run, sound }) {
    hit = -1;
    const fits = parts.map((p, i) => (p.id === row.top ? i : -1)).filter((i) => i >= 0);
    const place = fits[Math.floor(Math.random() * fits.length)] ?? 0;
    const aim = -(place + 0.5) * wide + (Math.random() - 0.5) * wide * 0.7;
    const far = turn + 360 * 6 + ((((aim - turn) % 360) + 360) % 360);
    const heard = ticker((name) => {
      sound(name);
      pin?.animate([{ transform: "rotate(-13deg)" }, { transform: "rotate(0deg)" }], { duration: 130, easing: "ease-out" });
    });
    await run.move(disc, [{ transform: `rotate(${turn}deg)` }, { transform: `rotate(${far}deg)` }], {
      duration: 6400,
      easing: SPIN,
      onframe: (node) => {
        const m = placeOf(node);
        heard(Math.floor(((Math.atan2(m.b, m.a) * 180) / Math.PI + 360) / wide));
      },
    });
    turn = far % 360;
    disc.style.transform = `rotate(${turn}deg)`;
    hit = place;
    await run.wait(700);
  }

  export function reset() {
    hit = -1;
  }
</script>

<div class="wheel" class:hit={hit >= 0} class:told style="--size:{size};--tone:{hit >= 0 ? toneOf(parts[hit]) : 'var(--accent)'}">
  <span class="glow"></span>
  <div class="round">
    <div class="disc" bind:this={disc}>
      <svg viewBox="-100 -100 200 200" aria-hidden="true">
        {#each parts as prize, i (i)}
          <g class="part" class:on={i === hit} style="--own:{hidden ? '#39445b' : toneOf(prize)}">
            <path d={slice(i, 20, 97.4)} fill={i % 2 ? "#0c1018" : "#151b29"} />
            <path class="lit" d={slice(i, 20, 97.4)} />
            <path d={slice(i, 97.4, 100)} fill="var(--own)" />
          </g>
        {/each}
        {#each parts as _, i (i)}<line y1="-20" y2="-100" transform="rotate({i * wide})" stroke="rgba(255,255,255,0.13)" stroke-width="0.2" />{/each}
      </svg>
      {#each parts as prize, i (i)}
        <div class="spoke" class:on={i === hit} style="transform:rotate({(i + 0.5) * wide}deg)">
          <Art {prize} {size} {hidden} />
          {#if !hidden}
            <b class:money={prize.kind === "account"}>{amountOf(prize, prize.count, prize.most) || prize.label}</b>
            {#if !set.hideChances && can.has(prize.id)}<small>{percent(can.get(prize.id))}</small>{/if}
            {#if known.get(prize.id)}<Lock g={known.get(prize.id)} />{/if}
          {/if}
        </div>
      {/each}
    </div>
  </div>
  <span class="pin" bind:this={pin}></span>

  <div class="hub r-win r-cap"><Cost size={34} /><Go size={56} wide={150} /><Say /></div>

  <div class="top air"><Head {set} center /><Tabs /></div>
  <div class="esc"><Close /></div>
  <div class="count air"><Count /><Pledge /></div>
  {#if told}
    <div class="loot" transition:fadeBlur>{#each haul as row, i (i)}<Loot {row} size={haul.length > 7 ? 104 : haul.length > 4 ? 132 : 176} />{/each}</div>
  {/if}
</div>

<style>
  .wheel {
    --d: calc(1560 * var(--u));
    background: linear-gradient(0deg, rgba(5, 7, 12, 0.7), rgba(5, 7, 12, 0.22) 70%, rgba(5, 7, 12, 0.5));
  }
  .round {
    position: absolute;
    left: calc(50% - var(--d) / 2);
    top: calc(100% - 700 * var(--u));
    width: var(--d);
    height: var(--d);
    border-radius: 50%;
    box-shadow:
      0 0 0 calc(12 * var(--u)) #0a0d14,
      0 0 0 calc(13.5 * var(--u)) var(--frame-ring),
      0 0 calc(110 * var(--u)) calc(6 * var(--u)) rgba(0, 0, 0, 0.6);
    animation: up 640ms var(--ease) both;
  }
  @keyframes up {
    from {
      transform: translateY(34%) rotate(-24deg);
    }
  }
  .disc {
    position: relative;
    width: 100%;
    height: 100%;
    will-change: transform;
  }
  svg {
    display: block;
    width: 100%;
    height: 100%;
  }
  .part,
  .spoke {
    transition: opacity 400ms var(--ease);
  }
  .hit .part:not(.on),
  .hit .spoke:not(.on) {
    opacity: 0.36;
  }
  .told .spoke.on {
    opacity: 0;
  }
  .lit {
    fill: var(--own);
    opacity: 0.07;
    transition: opacity 400ms var(--ease);
  }
  .part.on .lit {
    opacity: 0.5;
  }
  .spoke {
    position: absolute;
    left: calc(50% - 90 * var(--u));
    top: calc(44 * var(--u));
    width: calc(180 * var(--u));
    height: calc(50% - 44 * var(--u));
    transform-origin: 50% 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(3 * var(--u));
    line-height: 1.25;
  }
  .spoke b {
    font-family: var(--font-head);
    font-size: calc(21 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .money {
    color: #8fe6bb;
  }
  .spoke small {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .pin {
    position: absolute;
    left: calc(50% - 20 * var(--u));
    top: calc(100% - 744 * var(--u));
    width: calc(40 * var(--u));
    height: calc(70 * var(--u));
    background: linear-gradient(180deg, #a9e3ff, var(--accent) 60%);
    clip-path: polygon(50% 100%, 0 26%, 16% 0, 84% 0, 100% 26%);
    transform-origin: 50% 12%;
  }
  .hub {
    position: absolute;
    left: calc(50% - 205 * var(--u));
    top: calc(100% - 250 * var(--u));
    width: calc(410 * var(--u));
    height: calc(410 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(14 * var(--u));
    padding-top: calc(40 * var(--u));
    border-radius: 50%;
    background: #0d1119;
    text-align: center;
  }
  .hub :global(.go button) {
    padding: 0 calc(16 * var(--u));
  }
  .top {
    position: absolute;
    left: 50%;
    top: calc(56 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
  .count {
    position: absolute;
    left: calc(48 * var(--u));
    top: calc(44 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
  }
  .loot {
    position: absolute;
    left: 50%;
    top: calc(100% - 640 * var(--u));
    width: calc(1000 * var(--u));
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(14 * var(--u));
    transform: translateX(-50%);
  }
  .glow {
    position: absolute;
    left: calc(50% - 460 * var(--u));
    top: calc(100% - 1000 * var(--u));
    width: calc(920 * var(--u));
    height: calc(620 * var(--u));
    background: radial-gradient(closest-side, var(--tone), transparent);
    opacity: 0;
    transition: opacity 500ms var(--ease);
  }
  .hit .glow {
    opacity: 0.45;
  }
</style>
