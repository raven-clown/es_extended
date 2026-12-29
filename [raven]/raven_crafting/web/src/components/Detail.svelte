<script>
  import Altar from "./Altar.svelte";
  import Chips from "./Chips.svelte";
  import Guarantee from "./Guarantee.svelte";
  import Headline from "./Headline.svelte";
  import Segmented from "./Segmented.svelte";
  import Stats from "./Stats.svelte";
  import Takes from "./Takes.svelte";
  import { more, sideways } from "../lib/scroll.js";
  import { viewOf } from "../lib/view.svelte.js";

  let { recipe, pick, onmethod, tabbed = false } = $props();

  const v = viewOf(() => recipe, () => pick);
</script>

{#if tabbed}
  <div class="tabs" use:sideways>
    {#if v.methods.length > 1}<Segmented items={v.methods} value={v.method.index} onchange={onmethod} />{/if}
  </div>
{/if}
<div class="scroll" use:more>
  <Altar {recipe} {v} />
  <div class="about"><Headline {v} /></div>
  <Stats {v} />
  <div class="extra"><Guarantee {v} /><Chips {v} /></div>
  <Takes {v} />
</div>

<style>
  .tabs {
    --bleed: calc(8 * var(--u));
    flex-shrink: 0;
    display: flex;
    height: calc(41 * var(--u) + 2 * var(--bleed));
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
    gap: calc(10 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  .about {
    flex-shrink: 0;
    width: calc(380 * var(--u));
    max-width: 100%;
    align-self: center;
    text-align: center;
  }
  .extra {
    flex: 1 0 auto;
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
</style>
