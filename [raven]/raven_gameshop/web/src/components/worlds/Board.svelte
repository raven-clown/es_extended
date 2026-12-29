<script>
  import { untrack } from "svelte";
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
  import { t, toneOf, ui } from "../../lib/state.svelte.js";
  import { leftTotal, tornOf } from "../../lib/rules.js";
  import { game, goods, most, paidFor, rows, secret } from "../../lib/game.svelte.js";
  import { fill, num } from "../../lib/format.js";
  import { more } from "../../lib/scroll.js";

  let { set } = $props();

  const top = $derived(most());
  const all = $derived(goods());
  const haul = $derived(rows());
  const SHOWN = 100;

  let mine = $state.raw([]);
  let chosen = $state.raw([]);
  let shown = $state.raw(new Map());
  let turned = $state.raw(new Set());
  let before = untrack(() => leftTotal(set, ui.state)?.left ?? 0);

  const total = $derived(leftTotal(set, ui.state) ?? { left: 0, of: 1 });
  const torn = $derived(tornOf(total.of, total.left, SHOWN, mine));
  const cols = $derived(torn.length > 48 ? 10 : torn.length > 20 ? 8 : 5);
  const resting = $derived(ui.phase === "rest" || ui.phase === "won");

  $effect(() => {
    if (total.left > before) mine = [];
    before = total.left;
  });

  $effect(() => {
    const want = Math.min(game.count, top);
    const free = torn.map((gone, i) => (gone ? -1 : i)).filter((i) => i >= 0);
    if (ui.phase !== "rest") return;
    untrack(() => {
      const kept = chosen.filter((i) => free.includes(i)).slice(-want);
      const rest = free.filter((i) => !kept.includes(i));
      while (kept.length < want && rest.length > 0) kept.push(rest.splice(Math.floor(Math.random() * rest.length), 1)[0]);
      if (kept.length !== chosen.length || kept.some((at, i) => at !== chosen[i])) chosen = kept;
    });
  });

  function choose(i) {
    if (ui.phase !== "rest" || torn[i] || top < 1 || paidFor()) return;
    if (chosen.includes(i)) {
      if (chosen.length === 1) return;
      chosen = chosen.filter((at) => at !== i);
    } else {
      chosen = game.count < top && game.count > 1 ? [...chosen, i] : [...chosen.slice(1), i];
    }
    game.count = Math.max(1, chosen.length);
  }

  export async function play({ results, run, sound }) {
    const rows = results.filter((row) => !row.last);
    const free = torn.map((gone, i) => (gone ? -1 : i)).filter((i) => i >= 0 && !chosen.includes(i));
    let spots = chosen.filter((i) => !torn[i]);
    while (spots.length < rows.length && free.length > 0) spots = [...spots, free.splice(Math.floor(Math.random() * free.length), 1)[0]];
    spots = spots.slice(0, rows.length);
    chosen = spots;
    shown = new Map(spots.map((spot, i) => [spot, rows[i]]));
    await run.wait(200);
    for (const spot of spots) {
      turned = new Set([...turned, spot]);
      sound("flip");
      await run.wait(spots.length > 5 ? 130 : 260);
    }
    await run.wait(900);
    mine = [...mine, ...spots];
  }

  $effect(() => {
    if (!resting) return;
    shown = new Map();
    turned = new Set();
  });
</script>

<div class="board dim" class:live={ui.phase === "rest"}>
  <div class="left">
    <div class="air"><Head {set} /></div>
    <Tabs />
    <div class="ranks scroll" use:more>
      {#if haul.length > 0}
        <div class="haul">{#each haul as row, i (i)}<Loot {row} size={haul.length > 6 ? 98 : 134} />{/each}</div>
      {:else if !secret()}
        {#each all as g (g.id)}
          <div class="rank r-well" class:gone={g.gone} style="--own:{g.tone}">
            <Art prize={g.prize} size={62} />
            <span class="words"><b>{g.prize.label} <i class:money={g.prize.kind === "account"}>{g.amount}</i></b><small>{g.kind ? g.note : g.gone ? t("gone") : g.note}</small></span>
            <Lock {g} />
            {#if !g.kind && g.stock}<span class="left-of"><b>{num(g.left ?? 0)}</b><small>/ {num(g.stock)}</small></span><span class="bar"><i style="transform:scaleX({(g.left ?? 0) / g.stock})"></i></span>{/if}
          </div>
        {/each}
      {/if}
    </div>
    <Pledge />
    <div class="pay"><Cost /><Count /></div>
    <Say />
    <Go size={54} wide={200} />
  </div>

  <div class="right">
    <div class="count air"><b>{fill(t("left_total"), num(total.left), num(total.of))}</b><span>{t("ticket_hint")}</span><Close /></div>
    <div class="wall">
      <div class="grid" style="--cols:{cols};--rows:{Math.ceil(torn.length / cols)}">
        {#each torn as gone, i (i)}
          {@const row = shown.get(i)}
          <button type="button" class="ticket" class:gone class:on={chosen.includes(i) && !gone} class:turned={turned.has(i)} disabled={gone || ui.phase !== "rest"} style="--tone:{row ? toneOf(row.prize) : "var(--accent)"};--n:{(i % cols) + Math.floor(i / cols)}" onclick={() => choose(i)} aria-label={String(i + 1)}>
            <span class="turn"><span class="side front">{i + 1}</span><span class="side back">{#if row && turned.has(i)}<Art prize={row.prize} size={cols > 8 ? 46 : 64} />{/if}</span></span>
          </button>
        {/each}
      </div>
    </div>
  </div>
</div>

<style>
  .board {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(64 * var(--u));
  }
  .left {
    width: calc(430 * var(--u));
    max-height: calc(800 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
  }
  .ranks {
    display: flex;
    flex-direction: column;
    gap: calc(9 * var(--u));
    padding: calc(1 * var(--u));
  }
  .haul {
    display: flex;
    flex-wrap: wrap;
    gap: calc(10 * var(--u));
  }
  .rank {
    position: relative;
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    padding: calc(9 * var(--u)) calc(16 * var(--u)) calc(9 * var(--u)) calc(12 * var(--u));
    overflow: hidden;
  }
  .words {
    flex: 1;
    min-width: 0;
    line-height: 1.35;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  .words b {
    display: block;
  }
  .words i {
    font-style: normal;
  }
  .money {
    color: #8fe6bb;
  }
  small {
    font-size: calc(13 * var(--u));
    color: var(--own, var(--text-2));
  }
  .left-of b {
    font-size: calc(24 * var(--u));
  }
  .left-of small {
    color: var(--text-2);
  }
  .bar {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.07);
  }
  .bar i {
    display: block;
    height: 100%;
    background: var(--own);
    transform-origin: 0 50%;
    transition: transform 400ms var(--ease);
  }
  .rank.gone {
    opacity: 0.4;
  }
  .pay {
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .right {
    width: calc(790 * var(--u));
  }
  .count {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    margin-bottom: calc(18 * var(--u));
    font-size: calc(14 * var(--u));
  }
  .count b {
    font-size: calc(22 * var(--u));
  }
  .count span {
    flex: 1;
    color: var(--text-2);
  }
  .wall {
    perspective: calc(1900 * var(--u));
  }
  .grid {
    height: calc(700 * var(--u));
    display: grid;
    grid-template-columns: repeat(var(--cols), minmax(0, 1fr));
    grid-template-rows: repeat(var(--rows), minmax(0, 1fr));
    gap: calc(7 * var(--u));
    transform: rotateY(-9deg);
    transform-origin: 0 50%;
  }
  .ticket {
    position: relative;
    min-width: 0;
    padding: 0;
    border: 0;
    background: none;
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    perspective: calc(600 * var(--u));
    animation: tip 420ms var(--ease) calc(var(--n) * 14ms) both;
  }
  @keyframes tip {
    from {
      transform: translateY(calc(16 * var(--u)));
      opacity: 0;
    }
  }
  .live .ticket:not(.gone) {
    cursor: pointer;
  }
  .turn {
    position: absolute;
    inset: 0;
    transform-style: preserve-3d;
    transition: transform 520ms var(--ease);
  }
  .turned .turn {
    transform: rotateX(180deg);
  }
  .side {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    border-radius: calc(8 * var(--u));
    backface-visibility: hidden;
    -webkit-backface-visibility: hidden;
  }
  .front {
    background: linear-gradient(180deg, #262f45, #151b29);
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.12),
      0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  .live .ticket:not(.gone):hover .front {
    color: #fff;
    box-shadow: 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  .on .front,
  .live .on:not(.gone):hover .front {
    background: var(--accent);
    color: #04121d;
  }
  .back {
    background: linear-gradient(0deg, var(--tone) -30%, #10141e 90%);
    box-shadow: 0 0 0 calc(1.5 * var(--u)) var(--tone);
    transform: rotateX(180deg);
  }
  .ticket.gone .front {
    background: rgba(8, 10, 16, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    color: transparent;
  }
</style>
