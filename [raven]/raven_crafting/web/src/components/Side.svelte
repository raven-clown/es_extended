<script>
  import Chips from "./Chips.svelte";
  import Guarantee from "./Guarantee.svelte";
  import Headline from "./Headline.svelte";
  import Options from "./Options.svelte";
  import Ring from "./Ring.svelte";
  import Segmented from "./Segmented.svelte";
  import Stats from "./Stats.svelte";
  import Swap from "./Swap.svelte";
  import Takes from "./Takes.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { recipePictures } from "../lib/rules.js";
  import { glide, more, sideways } from "../lib/scroll.js";
  import { viewOf } from "../lib/view.svelte.js";

  let { recipe, pick, onmethod } = $props();

  const v = viewOf(() => recipe, () => pick);
  const below = $derived(v.takes.length + v.boosts.length + v.protects.length + v.extras.length + v.back.length > 0 || v.guarantee);
</script>

<div class="scroll" use:glide use:more>
  <div class="inner">
    <section class="hero plate">
      <div class="main">
        <div class="stand">
          <Ring base={v.base} more={(v.chance ?? 0) - (v.base ?? 0)} due={!!v.guarantee?.due} run={v.run} outcome={v.result?.outcome ?? null}>
            <Swap key={recipe.index} class="face"><Thing thing={v.face} srcs={recipePictures(recipe, ui.images)} eager /></Swap>
          </Ring>
        </div>
        <div class="about"><Headline {v} /></div>
      </div>
      <Stats {v} left />
    </section>
    {#if v.methods.length > 1}
      <div class="tabs" use:sideways><Segmented items={v.methods} value={v.method.index} onchange={onmethod} /></div>
    {/if}
    {#if below}
      <Swap key={v.key}>
        <div class="rest">
          <Guarantee {v} />
          <Chips {v} left />
          <Takes {v} rows />
          <Options {v} />
        </div>
      </Swap>
    {/if}
  </div>
</div>

<style>
  .scroll {
    --bleed: calc(4 * var(--u));
    flex: 0 1 auto;
    min-height: 0;
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
    transition: height var(--dur) var(--ease);
  }
  .inner,
  .rest,
  .hero {
    display: flex;
    flex-direction: column;
  }
  .inner,
  .rest {
    gap: calc(12 * var(--u));
  }
  .hero {
    gap: calc(12 * var(--u));
    padding: calc(14 * var(--u));
  }
  .main {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
  }
  .stand :global(.ring) {
    width: calc(92 * var(--u));
    height: calc(92 * var(--u));
  }
  .stand :global(.face) {
    width: 100%;
    height: 100%;
  }
  .about {
    flex: 1;
    min-width: 0;
  }
  .tabs {
    --bleed: calc(2 * var(--u));
    display: flex;
    max-width: calc(100% + 2 * var(--bleed));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: auto;
  }
  @media (prefers-reduced-motion: reduce) {
    .scroll {
      transition: none;
    }
  }
</style>
