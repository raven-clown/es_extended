<script>
  import { tick, untrack } from "svelte";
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
  import { chances, toneOf } from "../../lib/state.svelte.js";
  import { amountOf, drawFrom, stripOf } from "../../lib/rules.js";
  import { goods, rows, secret, several } from "../../lib/game.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { placeOf, SPIN, ticker } from "../../lib/play.js";
  import { sideways } from "../../lib/scroll.js";

  let { set } = $props();

  const EDGE = 8;

  let track = $state();
  let strip = $state.raw(untrack(() => stripOf(set.prizes, chances(), drawFrom(set.prizes, chances()), { length: EDGE, tail: EDGE }).strip));
  let centre = $state(EDGE);
  let hit = $state.raw(null);

  const all = $derived(goods());
  const haul = $derived(rows());

  const at = (place) => `translate3d(calc(${-place} * var(--step)), 0, 0)`;

  export async function play({ row, run, sound }) {
    hit = null;
    const lead = strip.slice(centre - EDGE, centre + EDGE + 1);
    const made = stripOf(set.prizes, chances(), { ...row.prize, count: row.count, most: undefined }, { lead, length: lead.length + 40, tail: EDGE });
    strip = made.strip;
    centre = EDGE;
    await tick();
    const step = track.scrollWidth / strip.length;
    const near = made.at + (Math.random() - 0.5) * 0.7;
    const heard = ticker(sound);
    await run.move(track, [{ transform: at(EDGE) }, { transform: at(near) }], {
      duration: 5600,
      easing: SPIN,
      onframe: (node) => heard(Math.round(-placeOf(node).m41 / step)),
    });
    await run.move(track, [{ transform: at(near) }, { transform: at(made.at) }], { duration: 300 });
    centre = made.at;
    hit = row;
    await run.wait(250);
  }

  export function reset() {
    hit = null;
  }
</script>

<div class="reel" class:hit style="--tone:{hit ? toneOf(hit.prize) : 'var(--accent)'}">
  <div class="top air"><Head {set} center /><Tabs /></div>
  <div class="esc"><Close /></div>

  <div class="band">
    <div class="track" bind:this={track} style="--at:{EDGE}">
      {#each strip as prize, i (i)}
        <div class="card" class:on={hit && i === centre}><Tile {prize} size={184} tall={1.14} amount={amountOf(prize, prize.count, prize.most)} hidden={secret() && !(hit && i === centre)} plain /></div>
      {/each}
    </div>
    <span class="mark"></span>
  </div>

  <div class="shelf" use:sideways>
    {#if several()}
      {#each haul as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} size={108} /></span>{/each}
    {:else if !secret()}
      {#each all as g (g.id)}<span in:dissolve><Tile prize={g.prize} size={108} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} /></span>{/each}
    {/if}
  </div>

  <div class="deal air">
    <Pledge /><Cost /><Count /><Go size={52} wide={250} />
  </div>
  <div class="say air"><Say /></div>
</div>

<style>
  .reel {
    --w: calc(184 * var(--u));
    --g: calc(12 * var(--u));
    --step: calc(var(--w) + var(--g));
    background: linear-gradient(180deg, rgba(5, 7, 12, 0.62), rgba(5, 7, 12, 0.3) 40%, rgba(5, 7, 12, 0.78));
  }
  .top {
    position: absolute;
    left: 50%;
    top: calc(120 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(14 * var(--u));
    transform: translateX(-50%);
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
  .band {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% - 178 * var(--u));
    height: calc(286 * var(--u));
    background: var(--plate, linear-gradient(180deg, rgba(14, 18, 28, 0.86), rgba(5, 7, 12, 0.72)));
    box-shadow:
      inset 0 calc(3 * var(--u)) 0 var(--frame-ring),
      inset 0 calc(-3 * var(--u)) 0 var(--frame-ring);
    animation: open 460ms var(--ease) both;
  }
  .band::after {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(90deg, rgba(5, 7, 12, 0.92), transparent 26%, transparent 74%, rgba(5, 7, 12, 0.92));
    pointer-events: none;
  }
  @keyframes open {
    from {
      transform: scaleY(0.6);
      opacity: 0;
    }
  }
  .track {
    position: absolute;
    top: calc(50% - var(--w) * 0.57);
    left: calc(50% - var(--step) / 2);
    display: flex;
    transform: translate3d(calc(var(--at) * -1 * var(--step)), 0, 0);
    will-change: transform;
  }
  .card {
    flex-shrink: 0;
    margin: 0 calc(var(--g) / 2);
    transition:
      opacity var(--dur) var(--ease),
      transform 460ms var(--ease);
  }
  .hit .card:not(.on) {
    opacity: 0.18;
  }
  .card.on {
    transform: scale(1.12);
  }
  .mark {
    position: absolute;
    left: 50%;
    top: 0;
    bottom: 0;
    width: calc(var(--w) + 34 * var(--u));
    transform: translateX(-50%);
    background: linear-gradient(180deg, var(--tone), transparent 32%, transparent 68%, var(--tone));
    opacity: 0.2;
    transition:
      background-color 400ms var(--ease),
      opacity 400ms var(--ease);
    pointer-events: none;
  }
  .hit .mark {
    opacity: 0.55;
  }
  .band::before {
    content: "";
    position: absolute;
    z-index: 2;
    left: 50%;
    top: 0;
    bottom: 0;
    width: calc(var(--w) + 34 * var(--u));
    transform: translateX(-50%);
    border: solid var(--tone);
    border-width: calc(3 * var(--u)) 0;
    pointer-events: none;
  }
  .shelf {
    position: absolute;
    left: 50%;
    top: calc(50% + 150 * var(--u));
    max-width: calc(100vw - 96 * var(--u));
    display: flex;
    gap: calc(10 * var(--u));
    padding: calc(4 * var(--u));
    overflow-x: auto;
    transform: translateX(-50%);
  }
  .deal {
    position: absolute;
    left: 50%;
    bottom: calc(94 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(34 * var(--u));
    transform: translateX(-50%);
  }
  .say {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(52 * var(--u));
    text-align: center;
  }
</style>
