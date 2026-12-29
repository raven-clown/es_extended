<script>
  import Actions from "./Actions.svelte";
  import Altar from "./Altar.svelte";
  import Gets from "./Gets.svelte";
  import Guarantee from "./Guarantee.svelte";
  import Headline from "./Headline.svelte";
  import Icon from "./Icon.svelte";
  import Segmented from "./Segmented.svelte";
  import Stats from "./Stats.svelte";
  import Swap from "./Swap.svelte";
  import Takes from "./Takes.svelte";
  import { more, sideways } from "../lib/scroll.js";
  import { viewOf } from "../lib/view.svelte.js";

  let { recipe, pick, tabbed = false, flow = true, onmethod, oncraft, onstop } = $props();

  const v = viewOf(() => recipe, () => pick);
</script>

<section class="pane r-well centre">
  {#if tabbed}
    <div class="tabs" use:sideways>
      {#if v.methods.length > 1}<Segmented items={v.methods} value={v.method.index} onchange={onmethod} />{/if}
    </div>
  {/if}
  <div class="show">
    <Altar {recipe} {v} />
    <div class="about"><Headline {v} /></div>
    <Stats {v} />
    <div class="sure"><Guarantee {v} /></div>
  </div>
  <div class="act"><Actions {recipe} {pick} {oncraft} {onstop} /></div>
</section>

{#if flow}
  <section class="pane r-well flow">
    <div class="scroll" use:more>
      <Takes {v} rows />
      <Swap key={v.key}>
        <div class="gets">
          {#if v.takes.length > 0 && v.gives.length > 0}<span class="arrow"><Icon name="arrow" size={16} /></span>{/if}
          <Gets {v} />
        </div>
      </Swap>
    </div>
  </section>
{/if}

<style>
  .centre {
    width: calc(470 * var(--u));
    align-items: center;
  }
  .tabs {
    --bleed: calc(8 * var(--u));
    flex-shrink: 0;
    max-width: calc(100% + 2 * var(--bleed));
    height: calc(41 * var(--u) + 2 * var(--bleed));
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
  .about {
    flex-shrink: 0;
    width: calc(380 * var(--u));
    max-width: 100%;
  }
  .about :global(h2) {
    font-size: calc(22 * var(--u));
  }
  .sure {
    flex-shrink: 0;
    width: calc(320 * var(--u));
    height: calc(18 * var(--u));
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
  .gets {
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  .arrow {
    align-self: center;
    flex-shrink: 0;
    display: flex;
    transform: rotate(90deg);
    color: var(--muted);
  }
</style>
