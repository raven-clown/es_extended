<script>
  import Card from "./Card.svelte";
  import Chain from "./Chain.svelte";
  import Gauge from "./Gauge.svelte";
  import Lane from "./Lane.svelte";
  import { cards, got, left, sweep, tip, total } from "../lib/rules.js";
  import { fill, short } from "../lib/format.js";
  import { ui } from "../lib/state.svelte.js";

  const work = $derived(ui.work);
  const ring = $derived(sweep(work));
  const hint = $derived(tip(work, ui.texts, ui.stop));
</script>

<div class="hud glide" class:open={ui.shown}>
  {#if work.way === "chain"}
    <Chain {work} />
  {:else}
    <div class="plate row">
      {#each cards(work.takes, left(work)) as thing}
        <Card {thing} />
      {/each}
      <span class="gap"><Lane w={work.takes.length > 1 ? 58 : 124} /></span>
      <div class="middle">
        <Gauge r={70} from={ring[0]} to={ring[1]} ms={work.running ? work.duration : 0} beat={work.beat}>
          <strong class:long={String(work.done).length > 3}>{short(work.done)}</strong>
          <small>{fill(ui.texts.hud_of, short(total(work)))}</small>
        </Gauge>
      </div>
      <span class="gap"><Lane w={58} /></span>
      {#each cards(work.gives, got(work), "+") as thing, i}
        <Card {thing} on={i === 0} />
      {/each}
      {#key work.lucky}
        {#if work.lucky}<i class="lucky"></i>{/if}
      {/key}
    </div>
  {/if}
  <div class="tip" class:none={!hint}>
    {#if hint}<i class="r-disc hole" class:wide={hint.key.length > 2}>{hint.key}</i><span>{hint.text}</span>{/if}
  </div>
</div>

<style>
  .hud {
    position: fixed;
    left: 0;
    right: 0;
    bottom: calc(var(--panel-bottom) * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    pointer-events: none;
  }
  .row {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(4 * var(--k));
    height: calc(112 * var(--k));
    padding: 0 calc(14 * var(--k));
  }
  .gap {
    display: flex;
    margin: 0 calc(7 * var(--k));
  }
  .middle {
    margin: calc(-14 * var(--k)) calc(-5 * var(--k));
  }
  strong {
    font-weight: 600;
    font-size: calc(38 * var(--k));
    line-height: calc(42 * var(--k));
    letter-spacing: -0.5px;
    text-shadow: 0 0 calc(14 * var(--k)) rgba(255, 255, 255, 0.28);
  }
  .long {
    font-size: calc(30 * var(--k));
  }
  small {
    font-size: calc(13 * var(--k));
    line-height: calc(16 * var(--k));
    color: #dbe3ef;
  }
  .lucky {
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 0 0 calc(1.5 * var(--k)) var(--accent);
    opacity: 0;
    animation: lucky 900ms var(--ease);
  }
  @keyframes lucky {
    from {
      opacity: 1;
    }
  }
  .tip {
    display: flex;
    align-items: center;
    gap: calc(13 * var(--k));
    height: calc(30 * var(--k));
    margin-top: calc(22 * var(--k));
    font-size: calc(15 * var(--k));
    color: #ffffff;
    text-shadow:
      0 1px 3px #000,
      0 0 8px rgba(0, 0, 0, 0.8);
    transition: opacity var(--in) var(--ease);
  }
  .none {
    opacity: 0;
  }
  .tip .r-disc {
    width: calc(30 * var(--k));
    height: calc(30 * var(--k));
    font-style: normal;
    font-weight: 600;
    font-size: calc(14 * var(--k));
  }
  .tip .wide {
    width: auto;
    padding: 0 calc(11 * var(--k));
    border-radius: 999px;
  }
  @media (prefers-reduced-motion: reduce) {
    .lucky {
      animation: none;
    }
    .tip {
      transition: none;
    }
  }
</style>
