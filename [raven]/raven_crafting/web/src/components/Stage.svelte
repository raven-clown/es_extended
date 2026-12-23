<script>
  import Actions from "./Actions.svelte";
  import Gets from "./Gets.svelte";
  import Guarantee from "./Guarantee.svelte";
  import Headline from "./Headline.svelte";
  import Icon from "./Icon.svelte";
  import Ring from "./Ring.svelte";
  import Segmented from "./Segmented.svelte";
  import Socket from "./Socket.svelte";
  import Stats from "./Stats.svelte";
  import Takes from "./Takes.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { recipePictures } from "../lib/rules.js";
  import { pageIn } from "../lib/motion.js";
  import { more, sideways } from "../lib/scroll.js";
  import { viewOf } from "../lib/view.svelte.js";

  let { recipe, pick, onmethod, oncraft, onstop } = $props();

  const v = viewOf(() => recipe, () => pick);
  const extra = $derived(v.takes.length + v.gives.length + v.back.length > 0);
</script>

<section class="pane centre">
  {#if v.methods.length > 1}
    <div class="slide" use:sideways><Segmented items={v.methods} value={v.method.index} onchange={onmethod} /></div>
  {/if}
  {#key recipe.index}
    <div class="show" in:pageIn>
      <div class="altar">
        <div class="col">
          {#each v.boosts as boost, i (boost.id)}
            <Socket thing={boost} note={v.boostNote(boost)} value={v.boosted(i)} max={v.room(i)} onchange={(n) => v.boost(i, n)} />
          {/each}
        </div>
        <div class="ringbox">
          <Ring base={v.base} more={(v.chance ?? 0) - (v.base ?? 0)} due={!!v.guarantee?.due} run={v.run} outcome={v.result?.outcome ?? null}>
            <Thing thing={v.face} srcs={recipePictures(recipe, ui.images)} />
          </Ring>
        </div>
        <div class="col">
          {#each v.protects as protect, i (protect.id)}
            <Socket thing={protect} note={v.protectNote(protect)} toggle on={v.isProtected(i)} disabled={!v.canProtect(i)} onchange={() => v.protect(i)} />
          {/each}
        </div>
      </div>
      <div class="about"><Headline {v} /></div>
      <Stats {v} />
      <div class="sure"><Guarantee {v} /></div>
    </div>
  {/key}
  <div class="act"><Actions {recipe} {pick} {oncraft} {onstop} /></div>
</section>

{#if extra}
  <section class="pane flow">
    {#key recipe.index}
      <div class="scroll" in:pageIn use:more>
        <Takes {v} rows />
        {#if v.takes.length > 0 && v.gives.length > 0}<span class="arrow"><Icon name="arrow" size={16} /></span>{/if}
        <Gets {v} />
      </div>
    {/key}
  </section>
{/if}

<style>
  .centre {
    width: calc(470 * var(--u));
    align-items: center;
  }
  .slide {
    --bleed: calc(2 * var(--u));
    flex-shrink: 0;
    max-width: 100%;
    display: flex;
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-x: auto;
  }
  .show {
    flex: 1;
    min-height: 0;
    width: 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(14 * var(--u));
    text-align: center;
  }
  .altar {
    width: 100%;
    display: grid;
    grid-template-columns: calc(96 * var(--u)) minmax(0, 1fr) calc(96 * var(--u));
    align-items: center;
    justify-items: center;
  }
  .col {
    width: 100%;
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .ringbox :global(.ring) {
    width: calc(220 * var(--u));
    height: calc(220 * var(--u));
  }
  .about {
    width: 100%;
    max-width: calc(380 * var(--u));
    min-width: 0;
  }
  .about :global(h2) {
    font-size: calc(22 * var(--u));
  }
  .sure {
    width: calc(320 * var(--u));
  }
  .sure:empty {
    display: none;
  }
  .act {
    width: 100%;
    --step-w: calc(196 * var(--u));
  }
  .flow {
    width: calc(320 * var(--u));
  }
  .scroll {
    --bleed: calc(4 * var(--u));
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  .arrow {
    align-self: center;
    flex-shrink: 0;
    display: flex;
    transform: rotate(90deg);
    color: var(--muted);
  }
</style>
