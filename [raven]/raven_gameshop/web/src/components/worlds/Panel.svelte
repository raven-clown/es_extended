<script>
  import Art from "../Art.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Icon from "../Icon.svelte";
  import Lock from "../Lock.svelte";
  import Loot from "../Loot.svelte";
  import Mark from "../Mark.svelte";
  import Picture from "../Picture.svelte";
  import Pledge from "../Pledge.svelte";
  import Price from "../Price.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { t, ui } from "../../lib/state.svelte.js";
  import { act, busy, costs, goods, kindText, pick, rows, secret, ways, won } from "../../lib/game.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { hopsOf } from "../../lib/rules.js";
  import { SWAY } from "../../lib/play.js";

  let { set } = $props();

  let body = $state();
  let box = $state();
  let tall = $state(0);
  let lit = $state(-1);
  let got = $state(0);
  let over = $state(null);

  const all = $derived(set.kind === "pick" ? goods().sort((a, b) => a.place - b.place) : goods());
  const haul = $derived(rows());
  const one = $derived(costs());
  const mine = $derived(ways().length < 2 && one.length === 1 && one[0].thing.kind === "item" && one[0].thing.label === set.label ? one[0] : null);
  const told = $derived(all.find((g) => g.id === over) ?? all.find((g) => ui.picks.includes(g.place)));
  const tells = $derived(!secret() && all.some((g) => g.prize.description));
  const size = $derived(haul.length > 6 ? 98 : haul.length > 1 ? 128 : 200);
  const images = $derived(set.image ? [set.image] : []);

  export async function play({ row, results, run, sound }) {
    tall = body.offsetHeight;
    got = 0;
    run.move(box, [{ transform: "rotate(0deg)" }, { transform: "rotate(-6deg)" }, { transform: "rotate(6deg)" }, { transform: "rotate(0deg)" }], { duration: 420, easing: SWAY });
    if (set.kind === "all") {
      for (let i = 0; i < all.length; i++) {
        got = i + 1;
        sound("tick");
        await run.wait(Math.max(50, 420 / all.length));
      }
    } else if (set.kind === "random" && !secret() && all.length > 1) {
      const drawn = all.map((g, i) => (g.kind ? -1 : i)).filter((i) => i >= 0);
      const top = [row, ...results].map((r) => drawn.findIndex((i) => all[i].id === r.top)).find((i) => i >= 0) ?? 0;
      const path = hopsOf(drawn.length, top);
      for (let i = 0; i < path.length; i++) {
        lit = drawn[path[i]];
        sound("tick");
        await run.wait(50 + 300 * Math.pow(i / (path.length - 1), 5));
      }
      sound("flip");
      await run.wait(420);
    } else await run.wait(420);
  }

  export function reset() {
    lit = -1;
    got = 0;
    tall = 0;
  }
</script>

<div class="panel dim">
  <section class="r-win r-cap" class:busy={busy()}>
    <header>
      <span class="box" bind:this={box}>{#if images.length}<Picture srcs={images} eager />{:else if mine}<Art prize={mine.thing} size={76} />{:else}<Mark icon={set.icon ?? "gift"} size={34} />{/if}</span>
      <span class="names">
        <b>{ui.title || set.label}</b>
        <span>{kindText()}</span>
        {#if mine}<small class:lacking={mine.lacking}>{fill(t("have"), mine.held)}</small>{/if}
      </span>
    </header>
    <Tabs />

    <div class="body scroll {set.kind}" class:won={won()} bind:this={body} style={tall ? `height:${tall}px` : ""} use:more>
      {#if won()}
        {#each haul as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} {size} /></span>{/each}
      {:else if secret()}
        <span class="secret"><Icon name="question" size={96} /><span>{t("unknown")}</span></span>
      {:else if set.kind === "pick"}
        {#each all as g (g.id)}
          {@const on = ui.picks.includes(g.place)}
          <button type="button" class="row" class:on aria-pressed={on} disabled={!g.can || busy()} style="--own:{g.tone}" onclick={() => pick(g.place)} onpointerenter={() => (over = g.id)} onpointerleave={() => (over = null)}>
            <span class="mark"></span>
            <Art prize={g.prize} size={52} />
            <span class="what"><b>{g.prize.label}</b><small>{g.note}</small></span>
            <span class="right"><b class:money={g.prize.kind === "account"}>{g.amount}</b>{#if g.prices.length}<Price prices={g.prices} size={22} />{/if}</span>
          </button>
        {/each}
      {:else}
        {#each all as g, i (g.id)}
          <div class="cell" class:lit={lit === i} class:got={i < got} class:gone={g.gone} role="presentation" style="--own:{g.tone}" onpointerenter={() => (over = g.id)} onpointerleave={() => (over = null)}>
            <span class="lamp"></span>
            <Art prize={g.prize} size={66} />
            <b>{g.prize.label}</b>
            <span><em class:money={g.prize.kind === "account"}>{g.amount}</em><small>{g.gone ? g.note : g.chance || (g.kind ? g.note : "")}</small></span>
            {#if g.target}<i><Lock {g} size={24} /></i>{/if}
          </div>
        {/each}
      {/if}
    </div>

    {#if tells}<p class="tell">{#if told && !won()}<b>{told.prize.label}</b> {told.prize.description ?? told.note}{:else if set.description}{set.description}{/if}</p>{/if}
    <Pledge />
    {#if !mine || set.most > 1}<div class="pay">{#if !mine}<Cost column={ways().length > 2} />{/if}<Count /></div>{/if}
    <footer>{#if !won()}<button type="button" class="shut r-pill" onclick={() => act.close()}>{t("close")}</button>{/if}<Go size={48} wide={0} /></footer>
  </section>
  <div class="say air"><Say /></div>
</div>

<style>
  .panel {
    display: grid;
    place-items: center;
  }
  section {
    width: calc(468 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    padding: calc(22 * var(--u)) calc(20 * var(--u)) calc(20 * var(--u));
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
  }
  .box {
    width: calc(76 * var(--u));
    height: calc(76 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    color: var(--accent);
    background: radial-gradient(closest-side, rgba(var(--accent-rgb), 0.3), transparent);
  }
  .names {
    min-width: 0;
    display: flex;
    flex-direction: column;
    line-height: 1.35;
    color: var(--text-2);
    font-size: calc(15 * var(--u));
  }
  .names b {
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .names small {
    font-size: calc(14 * var(--u));
    color: var(--accent);
  }
  .names .lacking {
    color: var(--red);
  }
  .body {
    max-height: calc(408 * var(--u));
    margin: 0 calc(-8 * var(--u));
    padding: calc(2 * var(--u)) calc(8 * var(--u));
  }
  .all,
  .random {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    align-content: start;
    gap: calc(4 * var(--u));
  }
  .pick {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
  }
  .body.won {
    display: flex;
    flex-flow: row wrap;
    align-items: center;
    align-content: center;
    justify-content: center;
    gap: calc(14 * var(--u)) calc(8 * var(--u));
    min-height: calc(190 * var(--u));
  }
  .cell {
    position: relative;
    min-width: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(8 * var(--u)) calc(4 * var(--u)) calc(9 * var(--u));
    line-height: 1.3;
    text-align: center;
    transition: opacity var(--dur) var(--ease);
  }
  .cell > :global(*) {
    position: relative;
  }
  .cell > .lamp {
    position: absolute;
    inset: 0;
    border-radius: calc(10 * var(--u));
    background: radial-gradient(90% 80% at 50% 100%, var(--own), transparent), rgba(255, 255, 255, 0.08);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--own);
    opacity: 0;
    transition: opacity 320ms var(--ease);
  }
  .lit > .lamp {
    opacity: 1;
    transition-duration: 40ms;
  }
  .got > .lamp {
    opacity: 0.6;
  }
  .cell > b {
    width: 100%;
    margin-top: calc(4 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(13.5 * var(--u));
    font-weight: 500;
  }
  .cell > span:last-of-type {
    display: flex;
    gap: calc(6 * var(--u));
    white-space: nowrap;
    font-size: calc(13 * var(--u));
  }
  .cell em {
    font-style: normal;
    font-weight: 600;
  }
  .cell small {
    font-size: inherit;
    color: var(--own);
  }
  .cell i {
    position: absolute;
    right: calc(4 * var(--u));
    top: calc(4 * var(--u));
  }
  .gone {
    opacity: 0.36;
  }
  .money {
    color: #8fe6bb;
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    flex-shrink: 0;
    min-height: calc(66 * var(--u));
    padding: calc(5 * var(--u)) calc(14 * var(--u)) calc(5 * var(--u)) calc(12 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    color: var(--text);
    font: inherit;
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur) var(--ease),
      box-shadow var(--dur) var(--ease);
  }
  .row:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.05);
  }
  .row.on,
  .row.on:hover:not(:disabled) {
    background-color: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 calc(14 * var(--u)) rgba(var(--accent-rgb), 0.25);
  }
  .row:disabled {
    cursor: default;
  }
  .row:disabled:not(.on) {
    opacity: 0.45;
  }
  .mark {
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    flex-shrink: 0;
    border-radius: 50%;
    box-shadow: inset 0 0 0 calc(2 * var(--u)) var(--faint);
    transition: box-shadow var(--dur) var(--ease);
  }
  .on .mark {
    box-shadow: inset 0 0 0 calc(6 * var(--u)) var(--accent);
  }
  .what {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    line-height: 1.35;
  }
  .what b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(16 * var(--u));
    font-weight: 500;
  }
  .what small {
    font-size: calc(13.5 * var(--u));
    color: var(--own);
  }
  .right {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    font-size: calc(15 * var(--u));
  }
  .right b {
    font-family: var(--font-head);
    font-weight: 600;
  }
  .secret {
    grid-column: 1 / -1;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(30 * var(--u)) 0;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }
  .secret :global(.icon) {
    color: var(--accent);
  }
  .tell {
    min-height: calc(42 * var(--u));
    margin: 0;
    font-size: calc(14.5 * var(--u));
    line-height: calc(21 * var(--u));
    color: var(--text-2);
  }
  .tell b {
    font-weight: 500;
    color: var(--text);
  }
  .pay {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
  }
  footer {
    display: flex;
    gap: calc(8 * var(--u));
  }
  footer > :global(.go) {
    flex: 1;
  }
  .shut {
    height: calc(48 * var(--u));
    padding: 0 calc(20 * var(--u));
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
  }
  .say {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(40 * var(--u));
    text-align: center;
  }
</style>
