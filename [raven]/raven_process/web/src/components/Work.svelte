<script>
  import Card from "./Card.svelte";
  import Chain from "./Chain.svelte";
  import Gauge from "./Gauge.svelte";
  import Key from "./Key.svelte";
  import Lane from "./Lane.svelte";
  import Rates from "./Rates.svelte";
  import { sides, sweep, tip, total, unit } from "../lib/rules.js";
  import { fill, short } from "../lib/format.js";
  import { swap } from "../lib/motion.js";
  import { ui } from "../lib/state.svelte.js";

  const work = $derived(ui.work);
  const ring = $derived(sweep(work));
  const hint = $derived(tip(work, ui.texts, ui.stop));
  const side = $derived(sides(work));
  const shape = $derived(work.way === "chain" ? `chain ${work.stations.length} ${work.gives.length}` : `${side.takes.length} ${side.gives.length}`);
  const number = $derived(work.offer ? work.can : work.done);
  const rates = $derived(work.offer ? work.rates.join("|") : "");
</script>

<div class="hud glide" class:open={ui.shown}>
  <div class="stage">
    {#key shape}
      <div class="scene" in:swap out:swap>
        {#if work.way === "chain"}
          <Chain {work} />
        {:else}
          <div class="plate row">
            {#each side.takes as thing}
              <Card {thing} />
            {/each}
            <span class="gap"><Lane w={work.takes.length > 1 ? 58 : 124} /></span>
            <div class="middle">
              <Gauge r={70} from={ring[0]} to={ring[1]} ms={work.running ? work.duration : 0} beat={work.beat}>
                <div class="numbers">
                  {#key work.offer ? `${work.label} ${work.rate}` : "work"}
                    <div class="number" in:swap out:swap>
                      <strong class:long={String(number).length > 3} class:nothing={work.offer && number < 1}>{short(number)}</strong>
                      <small>{work.offer ? unit(work, ui.texts) : fill(ui.texts.hud_of, short(total(work)))}</small>
                    </div>
                  {/key}
                </div>
              </Gauge>
            </div>
            <span class="gap"><Lane w={58} /></span>
            {#each side.gives as thing, i}
              <Card {thing} on={i === 0 && !thing.maybe} />
            {/each}
            {#key work.lucky}
              {#if work.lucky}<i class="lucky"></i>{/if}
            {/key}
          </div>
        {/if}
        {#if work.offer && work.others}
          <div class="turn" transition:swap><Key name={work.keys.before} size={34} /><Key name={work.keys.after} size={34} /></div>
        {/if}
      </div>
    {/key}
    {#key rates}
      <div class="above" in:swap out:swap>
        {#if rates}<Key name={work.keys.less} /><Rates labels={work.rates} at={work.rate} /><Key name={work.keys.more} />{/if}
      </div>
    {/key}
  </div>
  <div class="tip">
    {#key hint ? `${hint.key} ${hint.text}` : ""}
      <div class="line" in:swap out:swap>
        {#if hint}
          {#if hint.key}<Key name={hint.key} />{/if}<span>{hint.text}</span>
          {#each hint.notes ?? [] as note}<span class="note">{note}</span>{/each}
        {/if}
      </div>
    {/key}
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
  .stage,
  .tip,
  .numbers {
    display: grid;
    justify-items: center;
  }
  .stage {
    position: relative;
    align-items: end;
  }
  .scene,
  .line,
  .number {
    grid-area: 1 / 1;
  }
  .scene {
    position: relative;
  }
  .number {
    display: grid;
    justify-items: center;
  }
  .above {
    position: absolute;
    bottom: calc(100% + 26 * var(--k));
    display: flex;
    align-items: center;
    gap: calc(12 * var(--k));
    width: max-content;
  }
  .turn {
    position: absolute;
    left: calc(100% + 16 * var(--k));
    top: 50%;
    display: grid;
    gap: calc(12 * var(--k));
    transform: translateY(-50%);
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
  .nothing {
    color: var(--muted);
    text-shadow: none;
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
    height: calc(30 * var(--k));
    margin-top: calc(22 * var(--k));
  }
  .line {
    display: flex;
    align-items: center;
    gap: calc(13 * var(--k));
    max-width: 92vw;
    height: calc(30 * var(--k));
    font-size: calc(15 * var(--k));
    white-space: nowrap;
    color: #ffffff;
    text-shadow:
      0 1px 3px #000,
      0 0 8px rgba(0, 0, 0, 0.8);
  }
  .line span {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .note {
    margin-left: calc(4 * var(--k));
    color: var(--text-2);
  }
  @media (prefers-reduced-motion: reduce) {
    .lucky {
      animation: none;
    }
  }
</style>
