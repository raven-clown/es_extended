<script module>
  const seen = new Map();
</script>

<script>
  import { untrack } from "svelte";
  import Art from "../Art.svelte";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Go from "../Go.svelte";
  import Icon from "../Icon.svelte";
  import Mark from "../Mark.svelte";
  import Price from "../Price.svelte";
  import Purse from "../Purse.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import { isBig, t, ui } from "../../lib/state.svelte.js";
  import { busy, goods, pick, renews, ways } from "../../lib/game.svelte.js";
  import { fill, span } from "../../lib/format.js";
  import { rarityOf } from "../../lib/rules.js";
  import { fetchNui } from "../../lib/nui.js";
  import { sideways } from "../../lib/scroll.js";

  let { set } = $props();

  const key = untrack(() => `${set.name}:${ui.state.term}`);
  let turned = $state(untrack(() => (new URLSearchParams(location.search).has("turned") ? set.prizes.map((p) => p.id) : [...(seen.get(key) ?? [])])));

  const all = $derived(goods().sort((a, b) => a.place - b.place));
  const every = $derived(all.every((g) => turned.includes(g.id)));
  const left = $derived(renews());

  $effect(() => {
    seen.set(key, [...turned]);
  });

  function touch(g) {
    if (busy()) return;
    if (!turned.includes(g.id)) {
      turned = [...turned, g.id];
      fetchNui("sound", { name: isBig(g.prize) ? "rare" : "flip" });
    } else if (g.can) pick(g.place);
  }

  export async function play({ run, sound }) {
    sound("flip");
    await run.wait(500);
  }
</script>

<div class="market" style="--n:{all.length}">
  <div class="top air">
    <span class="title"><b>{ui.title || set.label}</b>{#if set.description}<small>{set.description}</small>{/if}</span>
    <Tabs />
    <Purse />
    <Close />
  </div>

  <div class="row" use:sideways>
    {#each all as g, i (g.id)}
      {@const open = turned.includes(g.id)}
      <button type="button" class:open class:on={ui.picks.includes(g.place)} class:off={!g.can} class:big={isBig(g.prize)} style="--i:{i};--own:{g.tone}" onclick={() => touch(g)} aria-label={open ? g.prize.label : t("market_hint")}>
        <span class="turn">
          <span class="side back"><span class="sign"><Mark icon={set.icon ?? "question"} size={58} /></span></span>
          <span class="side face">
            {#if open}
              <span class="less">{#if g.off}-{g.off}%{/if}</span>
              <span class="art"><Art prize={g.prize} size={186} /></span>
              <span class="words">
                <small>{rarityOf(ui.rarities, g.prize.rarity).label}</small>
                <b>{g.prize.label}</b>
                <span class:money={g.prize.kind === "account"}>{g.amount}</span>
              </span>
              <span class="foot">{#if g.can}<Price prices={g.prices} size={30} />{:else}{g.note}{/if}</span>
            {/if}
          </span>
        </span>
      </button>
    {/each}
  </div>

  <div class="low air">
    <span class="clock">{#if left != null}<Icon name="clock" size={20} />{fill(t("changes"), span(left, ui.locale))}{/if}</span>
    <div class="deal">
      {#if every && ui.picks.length > 0}
        {#if ways().length > 1}<Cost />{/if}
        <Go size={60} wide={290} />
      {:else if !every}<b>{t("market_hint")}</b>{/if}
      <Say />
    </div>
  </div>
</div>

<style>
  .market {
    background: radial-gradient(90% 60% at 50% 46%, rgba(5, 7, 12, 0.5), rgba(5, 7, 12, 0.92));
  }
  .top {
    position: absolute;
    left: calc(72 * var(--u));
    right: calc(48 * var(--u));
    top: calc(48 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(30 * var(--u));
  }
  .title {
    flex: 1;
    display: flex;
    flex-direction: column;
    line-height: 1.25;
  }
  .title b {
    font-family: var(--font-head);
    font-size: calc(44 * var(--u));
    font-weight: 600;
  }
  .title small {
    font-size: calc(17 * var(--u));
    color: var(--text-2);
  }
  .row {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% - 312 * var(--u));
    height: calc(630 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    padding: 0 calc(110 * var(--u));
    overflow-x: auto;
    perspective: calc(1800 * var(--u));
  }
  .row::before,
  .row::after {
    content: "";
    flex: 1;
  }
  button {
    position: relative;
    flex: 0 0 auto;
    width: calc(196 * var(--u));
    height: calc(500 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    transform: skewX(-7deg);
    transform-style: preserve-3d;
    cursor: pointer;
    animation: deal 700ms var(--ease) calc(var(--i) * 80ms) both;
  }
  @keyframes deal {
    from {
      transform: translateY(60%) skewX(-7deg);
      opacity: 0;
    }
  }
  .turn {
    position: absolute;
    inset: 0;
    transform-style: preserve-3d;
    transition: transform 820ms var(--ease);
  }
  button:hover .turn {
    transform: translateY(calc(-10 * var(--u)));
  }
  .open .turn {
    transform: rotateY(180deg);
  }
  .open:hover .turn {
    transform: translateY(calc(-6 * var(--u))) rotateY(180deg);
  }
  .open.on .turn {
    transform: translateY(calc(-22 * var(--u))) rotateY(180deg);
  }
  .side {
    position: absolute;
    inset: 0;
    overflow: hidden;
    border-radius: calc(8 * var(--u));
    backface-visibility: hidden;
    -webkit-backface-visibility: hidden;
  }
  .back {
    display: grid;
    place-items: center;
    background:
      linear-gradient(180deg, transparent 40%, rgba(var(--accent-rgb), 0.3)),
      repeating-linear-gradient(90deg, rgba(255, 255, 255, 0.035) 0 calc(2 * var(--u)), transparent 0 calc(14 * var(--u))),
      linear-gradient(180deg, #182033, #0a0d15);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.35),
      inset 0 calc(-3 * var(--u)) 0 var(--accent);
    color: var(--accent);
  }
  .sign {
    display: grid;
    place-items: center;
    transform: skewX(7deg);
    transition: transform var(--dur) var(--ease);
  }
  button:hover .sign {
    transform: skewX(7deg) scale(1.12);
  }
  .face {
    transform: rotateY(180deg);
    background:
      radial-gradient(130% 52% at 50% 104%, var(--own), transparent),
      linear-gradient(180deg, #1a2234, #0b0e17);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(255, 255, 255, 0.12),
      inset 0 calc(-3 * var(--u)) 0 var(--own);
  }
  .on .face {
    box-shadow:
      inset 0 0 0 calc(3 * var(--u)) var(--accent),
      inset 0 calc(-3 * var(--u)) 0 var(--accent);
  }
  .off .face > :not(.foot) {
    opacity: 0.4;
  }
  .face > * {
    position: absolute;
    left: 0;
    right: 0;
    transform: skewX(7deg);
  }
  .less {
    top: calc(22 * var(--u));
    padding-left: calc(34 * var(--u));
    font-family: var(--font-head);
    font-size: calc(34 * var(--u));
    font-weight: 600;
    line-height: 1;
    text-align: left;
    color: var(--accent);
  }
  .art {
    top: calc(82 * var(--u));
    display: grid;
    place-items: center;
  }
  .words {
    top: calc(296 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    line-height: 1.35;
    font-size: calc(17 * var(--u));
  }
  .words b {
    font-family: var(--font-head);
    font-size: calc(21 * var(--u));
    font-weight: 600;
  }
  .words small {
    font-size: calc(14.5 * var(--u));
    color: #fff;
  }
  .money {
    color: #8fe6bb;
  }
  .foot {
    bottom: calc(30 * var(--u));
    text-align: center;
    font-size: calc(16 * var(--u));
  }
  .foot :global(s) {
    color: rgba(255, 255, 255, 0.6);
  }
  .low {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(52 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(16 * var(--u));
  }
  .clock {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 500;
  }
  .deal {
    min-height: calc(96 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .deal b {
    font-size: calc(17 * var(--u));
    font-weight: 400;
    color: var(--text-2);
  }
</style>
