<script>
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Icon from "../Icon.svelte";
  import Loot from "../Loot.svelte";
  import Price from "../Price.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { chances, t, toneOf, ui } from "../../lib/state.svelte.js";
  import { amountOf, summaryOf } from "../../lib/rules.js";
  import { busy, goods, got, reason, won } from "../../lib/game.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { sideways } from "../../lib/scroll.js";

  let { set } = $props();

  const can = $derived(chances());
  const columns = $derived(goods().filter((g) => g.place && !g.kind).sort((a, b) => a.place - b.place));
  const locked = $derived(busy() || won());

  const picked = $derived(ui.picks.map((place) => set.prizes[place - 1]?.id));
  const extra = $derived(won() ? summaryOf(ui.results.filter((row) => !picked.includes(row.top))) : []);
  const mineOf = (id) => (won() ? summaryOf(ui.results.filter((row) => row.top === id))[0] : null);

  function pick(place) {
    if (busy()) return;
    if (won()) ui.phase = "rest";
    if (ui.picks.includes(place)) ui.picks = ui.picks.filter((p) => p !== place);
    else ui.picks = set.pick === 1 ? [place] : ui.picks.length < set.pick ? [...ui.picks, place] : ui.picks;
  }

  export async function play({ run, sound }) {
    sound("flip");
    await run.wait(700);
  }
</script>

<div class="choose" class:some={ui.picks.length > 0} class:locked style="--n:{columns.length}">
  <div class="columns" use:sideways>
    {#each columns as g, i (g.id)}
      {@const prize = g.prize}
      {@const on = ui.picks.includes(g.place)}
      {@const mine = on ? mineOf(prize.id) : null}
      {@const now = mine ? got(mine) : null}
      <button type="button" class="column" class:on disabled={!can.has(prize.id) && !on} aria-pressed={on} style="--own:{toneOf(prize)};--i:{i}" onclick={() => pick(g.place)}>
        <span class="beam"></span>
        <span class="art"><Art prize={mine?.prize ?? prize} size={columns.length > 5 ? 170 : 280} /></span>
        <span class="words air">
          <small>{g.note}</small>
          <b>{now?.title ?? prize.label}</b>
          <span>{now ? now.amount : amountOf(prize, prize.count, prize.most) || (prize.ammo ? fill(t("rounds"), prize.ammo) : "")}</span>
          {#if g.prices.length > 0 && !now}<Price prices={g.prices} size={26} />{/if}
        </span>
        <span class="tick">{#if on}<Icon name="check" size={20} />{/if}</span>
      </button>
    {/each}
  </div>
  <div class="top air"><Head {set} /><Tabs /><Cost /><Close /></div>
  {#if extra.length > 0}<div class="extra">{#each extra as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} size={112} /></span>{/each}</div>{/if}
  <div class="low air"><Say />{#if ui.picks.length > 0 || !reason()}<Go size={60} wide={280} />{:else}<b>{reason()}</b>{/if}</div>
</div>

<style>
  .columns {
    position: absolute;
    inset: 0;
    display: flex;
    overflow-x: auto;
  }
  .column {
    position: relative;
    flex: 1 1 0;
    min-width: calc(190 * var(--u));
    padding: 0;
    border: 0;
    overflow: hidden;
    background: linear-gradient(180deg, rgba(8, 10, 16, 0.86), rgba(12, 15, 23, 0.62) 50%, rgba(8, 10, 16, 0.92));
    box-shadow: inset calc(1 * var(--u)) 0 0 var(--frame-ring);
    color: var(--text);
    font: inherit;
    cursor: pointer;
    transition: flex-grow 520ms var(--ease);
    animation: fall 620ms var(--ease) calc(var(--i) * 70ms) both;
  }
  @keyframes fall {
    from {
      transform: translateY(-14%);
      opacity: 0;
    }
  }
  .column:hover:not(:disabled) {
    flex-grow: 1.22;
  }
  .column.on,
  .column.on:hover {
    flex-grow: 1.7;
  }
  .beam {
    position: absolute;
    inset: 0;
    background: radial-gradient(90% 46% at 50% 100%, var(--own), transparent), linear-gradient(0deg, var(--own), transparent 3%);
    opacity: 0.3;
    transition: opacity 520ms var(--ease);
  }
  .column:hover:not(:disabled) .beam {
    opacity: 0.55;
  }
  .column.on .beam {
    opacity: 0.95;
  }
  .column:disabled {
    cursor: default;
  }
  .column:disabled .art,
  .column:disabled .words {
    opacity: 0.32;
  }
  .column:disabled .beam {
    opacity: 0.06;
  }
  .some .column:not(.on) .art,
  .some .column:not(.on) .words {
    opacity: 0.5;
  }
  .locked .column:not(.on) {
    flex-grow: 0.6;
  }
  .art {
    position: absolute;
    left: 50%;
    top: 44%;
    transform: translate(-50%, -50%);
    transition:
      transform 520ms var(--ease),
      opacity 320ms var(--ease);
  }
  .column:hover:not(:disabled) .art {
    transform: translate(-50%, -53%) scale(1.05);
  }
  .column.on .art {
    transform: translate(-50%, -54%) scale(1.22);
  }
  .words {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(196 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.35;
    white-space: nowrap;
    transition: opacity 320ms var(--ease);
  }
  .words b {
    font-family: var(--font-head);
    font-size: calc(30 * var(--u));
    font-weight: 600;
  }
  .words small {
    font-size: calc(15 * var(--u));
    color: #dfe4ee;
  }
  .words > span:not(.prices) {
    min-height: 1.4em;
    font-size: calc(17 * var(--u));
    color: var(--text-2);
  }
  .tick {
    position: absolute;
    left: 50%;
    top: calc(150 * var(--u));
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
    margin-left: calc(-21 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--accent);
    color: #04121d;
    opacity: 0;
    transform: scale(0.7);
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  .on .tick {
    opacity: 1;
    transform: scale(1);
  }
  .top {
    position: absolute;
    left: calc(48 * var(--u));
    right: calc(48 * var(--u));
    top: calc(40 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(28 * var(--u));
  }
  .top > :global(.head) {
    flex: 1;
  }
  .extra {
    position: absolute;
    left: calc(48 * var(--u));
    bottom: calc(48 * var(--u));
    display: flex;
    gap: calc(10 * var(--u));
  }
  .low {
    position: absolute;
    left: 50%;
    bottom: calc(76 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
  }
  .low b {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 500;
  }
</style>
