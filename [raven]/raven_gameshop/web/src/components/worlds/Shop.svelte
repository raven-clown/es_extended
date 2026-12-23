<script>
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Icon from "../Icon.svelte";
  import Price from "../Price.svelte";
  import Purse from "../Purse.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { t, ui } from "../../lib/state.svelte.js";
  import { busy, goods, pick, renews } from "../../lib/game.svelte.js";
  import { fill, span } from "../../lib/format.js";
  import { rarityOf } from "../../lib/rules.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { GLIDE } from "../../lib/play.js";

  let { set } = $props();

  let hero = $state();

  const all = $derived(goods().sort((a, b) => a.place - b.place));
  const names = $derived(t("shelf"));
  const shelves = $derived(
    [
      { key: "turn", label: names[set.rotate?.every] ?? names.now, clock: set.rotate ? renews() : null, things: set.rotate ? all.filter((g) => !g.prize.fixed && !g.prize.timed) : [] },
      { key: "timed", label: names.timed, clock: null, things: all.filter((g) => g.prize.timed) },
      { key: "fixed", label: names.fixed, clock: null, things: all.filter((g) => !g.prize.timed && (g.prize.fixed || !set.rotate)) },
    ].filter((shelf) => shelf.things.length > 0)
  );
  const COLS = 4;
  const blanks = (n) => Array.from({ length: (COLS - (n % COLS)) % COLS });
  const chosen = $derived(all.find((g) => ui.picks.includes(g.place)));

  let last = null;

  $effect(() => {
    if (ui.picks.length > 0) last = ui.picks[0];
    else if (ui.phase === "rest") {
      const next = all.find((g) => g.place === last) ?? all.find((g) => g.can);
      if (next) ui.picks = [next.place];
    }
  });

  export async function play({ run, sound }) {
    sound("flip");
    await run.move(hero, [{ transform: "translateY(0px) scale(1)" }, { transform: "translateY(-18px) scale(1.14)", offset: 0.45 }, { transform: "translateY(0px) scale(1)" }], { duration: 620, easing: GLIDE });
  }
</script>

<div class="shop">
  <div class="top air"><Head {set} /><Tabs /><Purse /><Close /></div>

  <div class="shelves scroll" use:more>
    {#each shelves as shelf (shelf.key)}
      <section>
        <h3 class="air">{shelf.label}{#if shelf.clock != null}<small><Icon name="clock" size={15} />{fill(t("changes"), span(shelf.clock, ui.locale))}</small>{/if}</h3>
        <div class="board">
          {#each shelf.things as g (g.id)}
            {@const on = ui.picks.includes(g.place)}
            <button type="button" class:on class:off={!g.can} aria-pressed={on} disabled={busy()} style="--own:{g.tone}" onclick={() => pick(g.place)}>
              <span class="light"></span>
              <span class="stand"><Art prize={g.prize} size={118} />{#if g.amount}<em class:money={g.prize.kind === "account"}>{g.amount}</em>{/if}</span>
              <span class="tag">
                <b>{g.prize.label}</b>
                {#if g.can}<Price prices={g.prices} size={23} />{:else}<small>{g.note}</small>{/if}
                {#if g.ends != null}<small class="ends">{fill(t("ends"), span(g.ends, ui.locale))}</small>{/if}
              </span>
              {#if g.off}<span class="less">-{g.off}%</span>{/if}
            </button>
          {/each}
          {#each blanks(shelf.things.length) as _, i (i)}<span class="blank"><span class="tag"></span></span>{/each}
        </div>
      </section>
    {/each}
  </div>

  <aside class="air">
    {#if chosen}
      {#key chosen.id}
        <div class="show" in:dissolve style="--own:{chosen.tone}">
          <span class="halo"></span>
          <div class="hero" bind:this={hero}><Art prize={chosen.prize} size={290} /></div>
          <small class="rank">{rarityOf(ui.rarities, chosen.prize.rarity).label}</small>
          <b>{chosen.prize.label} {chosen.amount}</b>
          <p>{chosen.prize.description ?? ""}</p>
          {#if chosen.note && chosen.note !== rarityOf(ui.rarities, chosen.prize.rarity).label}<span class="note">{chosen.note}</span>{/if}
        </div>
      {/key}
      <Cost column />
      <Count width={260} />
    {:else}
      <div class="show empty"><Icon name="bag" size={64} /><p>{set.description ?? ""}</p></div>
    {/if}
    <Go size={58} wide={260} />
    <div class="say"><Say /></div>
  </aside>
</div>

<style>
  .shop {
    background: linear-gradient(90deg, rgba(5, 7, 12, 0.72), rgba(5, 7, 12, 0.5) 55%, rgba(5, 7, 12, 0.86));
  }
  .top {
    position: absolute;
    left: calc(72 * var(--u));
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(30 * var(--u));
  }
  .top > :global(.head) {
    flex: 1;
  }
  .shelves {
    position: absolute;
    left: calc(56 * var(--u));
    right: calc(50% - 150 * var(--u));
    top: calc(132 * var(--u));
    bottom: calc(40 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(26 * var(--u));
    padding: 0 calc(16 * var(--u)) calc(24 * var(--u));
  }
  section {
    flex-shrink: 0;
  }
  h3 {
    display: flex;
    align-items: baseline;
    gap: calc(18 * var(--u));
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
  }
  h3 small {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
    font-weight: 400;
    color: var(--text-2);
  }
  .board {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    row-gap: calc(18 * var(--u));
  }
  button {
    position: relative;
    display: flex;
    flex-direction: column;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    cursor: pointer;
  }
  .stand {
    position: relative;
    height: calc(142 * var(--u));
    display: flex;
    align-items: flex-end;
    justify-content: center;
    padding-bottom: calc(6 * var(--u));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  button:hover .stand {
    transform: translateY(calc(-4 * var(--u)));
  }
  .on .stand,
  .on:hover .stand {
    transform: translateY(calc(-10 * var(--u)));
  }
  .stand em {
    position: absolute;
    left: calc(50% + 30 * var(--u));
    bottom: calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-style: normal;
    font-weight: 600;
    text-shadow: 0 0 calc(4 * var(--u)) #05070c, 0 0 calc(8 * var(--u)) #05070c;
  }
  .light {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(100% - 142 * var(--u));
    height: calc(150 * var(--u));
    background: radial-gradient(54% 100% at 50% 100%, var(--own), transparent);
    opacity: 0.16;
    transition: opacity var(--dur) var(--ease);
  }
  .on .light {
    opacity: 0.6;
  }
  .tag {
    position: relative;
    flex: 1;
    min-height: calc(66 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(10 * var(--u)) calc(6 * var(--u)) 0;
    line-height: 1.35;
  }
  .tag::before {
    content: "";
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: calc(5 * var(--u));
    background: linear-gradient(180deg, rgba(214, 228, 255, 0.42), rgba(214, 228, 255, 0.1));
    box-shadow: 0 calc(8 * var(--u)) calc(14 * var(--u)) rgba(0, 0, 0, 0.4);
  }
  .tag::after {
    content: "";
    position: absolute;
    left: 14%;
    right: 14%;
    top: 0;
    height: calc(5 * var(--u));
    background: var(--accent);
    transform: scaleX(0);
    transition: transform var(--dur) var(--ease);
  }
  .on .tag::after {
    transform: scaleX(1);
  }
  .blank {
    padding-top: calc(142 * var(--u));
  }
  .tag b {
    font-size: calc(15 * var(--u));
    font-weight: 500;
  }
  .tag small {
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .tag .ends {
    color: var(--warn);
  }
  .off .stand {
    opacity: 0.35;
  }
  .less {
    position: absolute;
    left: calc(16 * var(--u));
    top: calc(12 * var(--u));
    padding: 0 calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent);
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: #04121d;
  }
  .money {
    color: #8fe6bb;
  }
  aside {
    position: absolute;
    right: calc(100 * var(--u));
    top: calc(140 * var(--u));
    bottom: calc(56 * var(--u));
    width: calc(380 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: flex-end;
    gap: calc(18 * var(--u));
  }
  .show {
    position: relative;
    flex: 1;
    width: 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    line-height: 1.35;
    text-align: center;
  }
  .hero {
    margin-bottom: calc(12 * var(--u));
  }
  .halo {
    position: absolute;
    left: 50%;
    top: 40%;
    width: calc(520 * var(--u));
    height: calc(520 * var(--u));
    margin: calc(-260 * var(--u));
    background: radial-gradient(closest-side, var(--own), transparent);
    opacity: 0.34;
  }
  .show > :not(.halo) {
    position: relative;
  }
  .show b {
    font-family: var(--font-head);
    font-size: calc(30 * var(--u));
    font-weight: 600;
  }
  .rank {
    font-size: calc(16 * var(--u));
    color: var(--own);
  }
  p {
    max-width: calc(320 * var(--u));
    margin: 0;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }
  .note {
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  .empty {
    gap: calc(14 * var(--u));
    color: var(--muted);
  }
  aside > :global(.ways),
  aside > :global(.go) {
    width: calc(300 * var(--u));
  }
  .say {
    min-height: calc(22 * var(--u));
    text-align: center;
  }
</style>
