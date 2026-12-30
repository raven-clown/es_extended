<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { faceOf, stateOf, toneOf } from "../lib/offers.js";
  import { short, countOf, fullOf } from "../lib/format.js";
  import { shuffle, tileIn, tileOut, fadeBlur, reduced, sideways } from "../lib/motion.js";

  const MARKS = { locked: "lock", done: "check", sold_out: "stack" };

  let { offers, selectedId, resetting = false, onpick, roll = $bindable() } = $props();

  let before = $state(false);
  let after = $state(false);

  function edges() {
    if (!roll) return;
    before = roll.scrollLeft > 2;
    after = roll.scrollLeft + roll.clientWidth < roll.scrollWidth - 2;
  }

  $effect(() => {
    if (!roll) return;
    offers.length;
    edges();
    const seen = new ResizeObserver(edges);
    seen.observe(roll);
    return () => seen.disconnect();
  });

  $effect(() => {
    if (!selectedId || !roll) return;
    roll.querySelector('[aria-pressed="true"]')?.scrollIntoView({ inline: "nearest", block: "nearest", behavior: reduced() ? "auto" : "smooth" });
  });
</script>

<div class="t-skel strip" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
  <div class="t-skel-skeleton is-pulsing">
    <div class="roll">
      {#each Array(5) as _, i (i)}<div class="piece blank"><span class="sheet"></span></div>{/each}
    </div>
  </div>
  <div class="t-skel-content">
    <div class="roll" class:before class:after bind:this={roll} use:sideways onscroll={edges}>
      {#each offers as offer (offer.id)}
        {@const state = stateOf(offer, ui.view)}
        {@const { pic, main, more } = faceOf(offer)}
        <div class="piece" animate:shuffle out:tileOut onoutroend={() => setTimeout(edges)}>
          <button type="button" class="stamp {state}" aria-pressed={offer.id === selectedId} title={offer.locked ?? offer.label} onclick={() => onpick?.(offer.id)} in:tileIn>
            <span class="sheet"></span>
            <span class="pic"><Art e={pic} price={offer.give.includes(pic)} /></span>
            <span class="text">
              <span class="name">{offer.label}</span>
              <span class="gets tone-{toneOf(main)}" title={fullOf(main, main.count)}>
                {#if main.t === "tickets"}<Icon name="ticket" size={15} />{/if}
                <span>{main.t === "account" ? countOf(main)(main.count) : short(main.count)}</span>
                {#if main.t === "item"}<span class="mini"><Art e={main} price={offer.give.includes(main)} /></span>{/if}
                {#if more.length}<span class="more">+{more.length}</span>{/if}
              </span>
            </span>
            {#if MARKS[state]}<span class="mark" transition:fadeBlur><Icon name={MARKS[state]} size={12} /></span>{/if}
          </button>
        </div>
      {/each}
    </div>
    {#if !ui.loading && offers.length === 0}<div class="nothing" transition:fadeBlur>{t("empty")}</div>{/if}
  </div>
</div>

<style>
  .strip {
    height: calc(100 * var(--u));
  }
  .roll {
    position: relative;
    height: 100%;
    display: flex;
    padding-top: calc(12 * var(--u));
    overflow-x: auto;
    overflow-y: hidden;
  }
  .roll::before,
  .roll::after {
    content: "";
    margin: auto;
  }
  .before {
    -webkit-mask-image: linear-gradient(90deg, transparent, #000 calc(48 * var(--u)));
  }
  .after {
    -webkit-mask-image: linear-gradient(270deg, transparent, #000 calc(48 * var(--u)));
  }
  .before.after {
    -webkit-mask-image: linear-gradient(90deg, transparent, #000 calc(48 * var(--u)), #000 calc(100% - 48 * var(--u)), transparent);
  }
  .piece {
    position: relative;
    flex: 1 0 calc(180 * var(--u));
    min-width: 0;
    max-width: calc(220 * var(--u));
    height: calc(84 * var(--u));
  }
  .stamp {
    position: relative;
    width: 100%;
    height: 100%;
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    padding: 0 calc(16 * var(--u));
    border: 0;
    background: none;
    text-align: left;
    cursor: pointer;
    transition: transform var(--dur) var(--ease);
  }
  .sheet {
    --r: calc(8 * var(--u));
    --edge: calc(var(--r) + 0.6px);
    position: absolute;
    inset: 0;
    background:
      linear-gradient(180deg, rgba(255, 255, 255, 0.07), rgba(255, 255, 255, 0.02)),
      linear-gradient(var(--surface-1), var(--surface-1));
    -webkit-mask-image:
      radial-gradient(circle at 0 0, transparent var(--r), #000 var(--edge)),
      radial-gradient(circle at 100% 0, transparent var(--r), #000 var(--edge)),
      radial-gradient(circle at 0 100%, transparent var(--r), #000 var(--edge)),
      radial-gradient(circle at 100% 100%, transparent var(--r), #000 var(--edge));
    -webkit-mask-size: 51% 51%;
    -webkit-mask-position: 0 0, 100% 0, 0 100%, 100% 100%;
    -webkit-mask-repeat: no-repeat;
  }
  .sheet::after {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.34), rgba(var(--accent-rgb), 0.16));
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .piece + .piece::before {
    content: "";
    position: absolute;
    z-index: 1;
    left: 0;
    top: calc(12 * var(--u));
    bottom: calc(12 * var(--u));
    border-left: calc(1.5 * var(--u)) dashed rgba(255, 255, 255, 0.16);
    pointer-events: none;
  }
  .stamp:hover .sheet::after {
    opacity: 0.35;
  }
  .stamp[aria-pressed="true"] {
    transform: translateY(calc(-8 * var(--u)));
  }
  .stamp[aria-pressed="true"] .sheet::after {
    opacity: 1;
  }
  .stamp:focus-visible {
    outline-offset: calc(-3 * var(--u));
  }
  .pic {
    position: relative;
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    flex-shrink: 0;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .pic :global(.ph) {
    width: 100%;
    height: 100%;
  }
  .text {
    position: relative;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .name {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    overflow: hidden;
    overflow-wrap: anywhere;
    font-family: var(--font-body);
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    line-height: 1.35;
    color: var(--text);
  }
  .gets {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .gets.tone-ok {
    color: var(--ok);
  }
  .gets.tone-warn {
    color: var(--warn);
  }
  .more {
    font-size: calc(11.5 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .mini {
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
  }
  .mini :global(.ph span) {
    font-size: calc(9 * var(--u));
  }
  .mark {
    position: absolute;
    bottom: calc(12 * var(--u));
    right: calc(14 * var(--u));
    color: var(--text-2);
  }
  .stamp:not(.ok) .pic,
  .stamp:not(.ok) .text {
    opacity: 0.55;
  }
  .stamp[aria-pressed="true"] .pic,
  .stamp[aria-pressed="true"] .text {
    opacity: 1;
  }
  .nothing {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  @media (prefers-reduced-motion: reduce) {
    .stamp,
    .sheet::after,
    .pic,
    .text {
      transition: none;
    }
  }
</style>
