<script>
  import Chips from "./Chips.svelte";
  import Guarantee from "./Guarantee.svelte";
  import Headline from "./Headline.svelte";
  import Options from "./Options.svelte";
  import Ring from "./Ring.svelte";
  import Segmented from "./Segmented.svelte";
  import Stats from "./Stats.svelte";
  import Takes from "./Takes.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { recipePictures } from "../lib/rules.js";
  import { pageIn } from "../lib/motion.js";
  import { more, sideways } from "../lib/scroll.js";
  import { viewOf } from "../lib/view.svelte.js";

  let { recipe, pick, onmethod, side = false } = $props();

  const v = viewOf(() => recipe, () => pick);
  const wide = $derived(side || v.boosts.length + v.protects.length > 0);
</script>

{#key recipe.index}
  <div class="detail" class:sided={side} in:pageIn>
    {#if v.methods.length > 1}
      <div class="slide" use:sideways><Segmented items={v.methods} value={v.method.index} onchange={onmethod} /></div>
    {/if}

    <div class="scroll" use:more>
      <section class="hero rim" class:wide>
        <div class="main">
          <div class="stand">
            <Ring base={v.base} more={(v.chance ?? 0) - (v.base ?? 0)} due={!!v.guarantee?.due} run={v.run} outcome={v.result?.outcome ?? null}>
              <Thing thing={v.face} srcs={recipePictures(recipe, ui.images)} />
            </Ring>
          </div>
          <div class="about">
            <Headline {v} />
            {#if !side}<div class="stats"><Stats {v} left={wide} /></div>{/if}
          </div>
        </div>
        {#if side}<Stats {v} left />{/if}
        <Guarantee {v} />
        <Chips {v} left={wide} />
      </section>
      <Takes {v} rows={side} />
      <Options {v} single={side} />
    </div>
  </div>
{/key}

<style>
  .detail {
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
  }
  .slide {
    --bleed: calc(2 * var(--u));
    flex-shrink: 0;
    display: flex;
    max-width: calc(100% + 2 * var(--bleed));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: auto;
  }
  .scroll {
    --bleed: calc(4 * var(--u));
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  section {
    flex-shrink: 0;
    min-width: 0;
    display: flex;
    flex-direction: column;
  }
  .hero {
    flex: 1 0 auto;
    gap: calc(10 * var(--u));
    padding: calc(12 * var(--u));
  }
  .main {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(12 * var(--u));
    text-align: center;
  }
  .stand {
    position: relative;
    flex: 1;
    width: 100%;
    min-height: calc(120 * var(--u));
    max-height: calc(230 * var(--u));
    display: flex;
    justify-content: center;
  }
  .stand > :global(.ring) {
    position: absolute;
    top: 0;
    height: 100%;
    width: auto;
    aspect-ratio: 1;
  }
  .about {
    min-width: 0;
    width: 100%;
    display: flex;
    flex-direction: column;
  }
  .wide .main {
    flex-direction: row;
    gap: calc(16 * var(--u));
    text-align: left;
  }
  .wide .stand {
    flex: 0 0 calc(126 * var(--u));
    height: calc(126 * var(--u));
  }
  .wide .about {
    flex: 1;
  }
  .stats {
    margin-top: calc(10 * var(--u));
  }
  .sided .hero,
  .sided .main {
    flex: 0 0 auto;
  }
  .sided .main {
    gap: calc(14 * var(--u));
  }
  .sided .stand {
    flex-basis: calc(92 * var(--u));
    min-height: 0;
    height: calc(92 * var(--u));
  }
</style>
