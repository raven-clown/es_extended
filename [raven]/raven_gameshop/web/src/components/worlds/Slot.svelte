<script>
  import { tick, untrack } from "svelte";
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Lock from "../Lock.svelte";
  import Loot from "../Loot.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { chances, t, toneOf } from "../../lib/state.svelte.js";
  import { amountOf, drawFrom, lineOf } from "../../lib/rules.js";
  import { costs, goods, got, paidFor, rows, secret, several, won } from "../../lib/game.svelte.js";
  import { SPIN } from "../../lib/play.js";
  import { sideways } from "../../lib/scroll.js";

  let { set } = $props();

  const reels = untrack(() => set.slot?.reels ?? 3);
  const lines = untrack(() => set.slot?.rows ?? 1);
  const some = () => drawFrom(set.prizes, chances());
  const many = (n) => Array.from({ length: n }, some);

  let columns = $state.raw(Array.from({ length: reels }, () => many(lines)));
  let tracks = $state([]);
  let lever = $state();
  let hit = $state.raw(null);

  const all = $derived(goods().filter((g) => g.prize.kind !== "nothing"));
  const haul = $derived(rows());
  const best = $derived(haul.length ? got(haul[0]) : null);
  const cost = $derived(costs()[0]);

  export async function play({ row, run, sound }) {
    hit = null;
    const face = { ...row.prize, count: row.count, most: undefined };
    const line = lineOf(set.prizes, face, reels);
    const ends = line.map((prize) => (lines === 3 ? [some(), prize, some()] : [prize]));
    columns = columns.map((old, i) => [...ends[i], ...many(16 + i * 8), ...old.slice(0, lines)]);
    run.move(lever, [{ transform: "scaleY(1)" }, { transform: "scaleY(-0.72)" }, { transform: "scaleY(1)" }], { duration: 700 });
    await tick();
    await Promise.all(
      tracks.map(async (track, i) => {
        await run.move(track, [{ transform: `translate3d(0, calc(${lines - columns[i].length} * var(--cell)), 0)` }, { transform: "translate3d(0, 0, 0)" }], { duration: 1700 + i * 620, easing: SPIN });
        sound("tick");
      })
    );
    columns = ends;
    if (row.prize.kind !== "nothing") hit = face;
    await run.wait(hit ? 650 : 350);
  }

  export function reset() {
    hit = null;
  }
</script>

<div class="slot rows-{lines}" class:hit style="--reels:{reels};--tone:{hit ? toneOf(hit) : 'var(--accent)'}">
  <div class="unit">
    <div class="cap"><Head {set} /><Tabs /><Close /></div>

    <div class="pays" use:sideways>
      {#if several()}
        {#each haul as row, i (i)}<Loot {row} size={92} />{/each}
      {:else if !secret()}
        {#each all as g (g.id)}
          <span class="pay" class:gone={g.gone} style="--own:{g.tone}">
            <i>{#each Array(reels) as _, i (i)}<Art prize={g.prize} size={27} />{/each}</i>
            <span><b>{g.amount || g.prize.label}</b><small>{g.gone ? g.note : g.chance || g.note}</small></span>
            <Lock {g} size={22} />
          </span>
        {/each}
      {/if}
    </div>

    <div class="windows">
      {#each columns as column, i (i)}
        <div class="drum">
          <div class="track" bind:this={tracks[i]}>
            {#each column as prize, at (at)}
              <div class="cell" class:line={at === (lines === 3 ? 1 : 0)}>
                <Art {prize} size={lines === 3 ? 84 : 150} hidden={secret() && !won()} />
                <b class:money={prize.kind === "account"}>{secret() && !won() ? "" : amountOf(prize, prize.count, prize.most) || (prize.kind === "nothing" ? "" : prize.label)}</b>
              </div>
            {/each}
          </div>
        </div>
      {/each}
      <span class="payline"></span>
      <div class="arm"><span class="lever" bind:this={lever}><i></i></span><span class="socket"></span></div>
    </div>

    <div class="meters">
      {#if !paidFor()}
        <span><small>{t("credit")}</small><b class:money={cost?.thing.kind === "account"} class:lacking={cost?.lacking}>{cost ? cost.held : t("free")}</b></span>
        <span><small>{t("bet")}</small><b class:money={cost?.thing.kind === "account"}>{cost ? cost.amount || cost.label : t("free")}</b></span>
      {/if}
      <span class="win" class:lit={best && !best.blank} style="--own:{best?.tone}"><small>{t("win")}</small><b>{best ? (best.blank ? best.title : best.amount || best.title) : ""}</b></span>
    </div>
    <div class="desk"><Count /><div class="note"><Say /><Pledge /></div><Go size={58} wide={200} /></div>
  </div>
</div>

<style>
  .slot {
    --cell: calc(250 * var(--u));
    --rows: 1;
    display: grid;
    place-items: center;
    background: radial-gradient(60% 70% at 50% 50%, rgba(5, 7, 12, 0.66), rgba(5, 7, 12, 0.3));
  }
  .rows-3 {
    --cell: calc(136 * var(--u));
    --rows: 3;
  }
  .unit {
    width: calc(820 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(18 * var(--u));
  }
  .cap {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--u));
  }
  .cap > :global(.head) {
    flex: 1;
  }
  .pays {
    min-height: calc(56 * var(--u));
    display: flex;
    gap: calc(8 * var(--u));
    padding: calc(2 * var(--u));
    overflow-x: auto;
  }
  .pay {
    flex: 1 0 auto;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(9 * var(--u)) calc(12 * var(--u));
    border-radius: calc(12 * var(--u));
    background: radial-gradient(90% 90% at 50% 120%, var(--own), transparent), var(--plate, rgba(12, 15, 23, 0.9));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .pay i {
    display: flex;
  }
  .pay span {
    display: flex;
    flex-direction: column;
    line-height: 1.25;
  }
  .pay b {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  small {
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
  .gone {
    opacity: 0.4;
  }
  .windows {
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--reels), minmax(0, 1fr));
    gap: calc(12 * var(--u));
  }
  .drum {
    position: relative;
    height: calc(var(--rows) * var(--cell));
    overflow: hidden;
    border-radius: calc(14 * var(--u));
    background: linear-gradient(180deg, #06080d, #141a27 50%, #06080d);
    box-shadow:
      0 0 0 calc(3 * var(--u)) var(--frame-ring),
      0 calc(24 * var(--u)) calc(50 * var(--u)) calc(-24 * var(--u)) #000;
  }
  .drum::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(5, 7, 12, 0.94), transparent 34%, transparent 66%, rgba(5, 7, 12, 0.94));
    pointer-events: none;
  }
  .track {
    will-change: transform;
  }
  .cell {
    height: var(--cell);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(4 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .cell b {
    min-height: calc(24 * var(--u));
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  .money {
    color: #8fe6bb;
  }
  .hit .cell:not(.line) {
    opacity: 0.25;
  }
  .payline {
    position: absolute;
    left: calc(-16 * var(--u));
    right: calc(-16 * var(--u));
    top: calc(50% - var(--cell) / 2);
    height: var(--cell);
    border-radius: calc(14 * var(--u));
    background: linear-gradient(90deg, var(--tone), transparent 9%, transparent 91%, var(--tone));
    opacity: 0.34;
    transition: opacity 400ms var(--ease);
    pointer-events: none;
  }
  .hit .payline {
    opacity: 1;
  }
  .arm {
    position: absolute;
    left: calc(100% + 40 * var(--u));
    top: 50%;
    width: calc(40 * var(--u));
    height: 0;
  }
  .socket {
    position: absolute;
    left: 0;
    top: calc(-46 * var(--u));
    width: calc(26 * var(--u));
    height: calc(92 * var(--u));
    border-radius: calc(13 * var(--u));
    background: linear-gradient(90deg, #0c1018, #2b354b 50%, #0c1018);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--frame-ring);
  }
  .lever {
    position: absolute;
    left: calc(9 * var(--u));
    bottom: 0;
    width: calc(8 * var(--u));
    height: calc(178 * var(--u));
    border-radius: calc(4 * var(--u));
    background: linear-gradient(90deg, #4c5872, #c3ccdd 45%, #4c5872);
    transform-origin: 50% 100%;
  }
  .lever i {
    position: absolute;
    left: calc(-13 * var(--u));
    top: calc(-26 * var(--u));
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 36% 30%, #d6f2ff, var(--accent) 46%, #034268);
  }
  .meters {
    display: grid;
    grid-template-columns: 1fr 1fr 1.4fr;
    gap: calc(12 * var(--u));
  }
  .meters > span {
    height: calc(58 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(10 * var(--u));
    padding: 0 calc(22 * var(--u));
    border-radius: 999px;
    background: var(--plate, rgba(12, 15, 23, 0.86));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    transition: background-color var(--dur) var(--ease);
  }
  .meters small {
    font-size: calc(13 * var(--u));
  }
  .meters b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
  }
  .meters .lacking {
    color: var(--red);
  }
  .meters .lit {
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--own),
      0 0 calc(16 * var(--u)) var(--own);
  }
  .meters > span:only-child {
    grid-column: 1 / -1;
  }
  .desk {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(20 * var(--u));
  }
  .note {
    flex: 1;
    text-align: center;
  }
</style>
