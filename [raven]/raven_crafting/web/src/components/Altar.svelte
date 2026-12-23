<script>
  import Ring from "./Ring.svelte";
  import Socket from "./Socket.svelte";
  import Swap from "./Swap.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { recipePictures } from "../lib/rules.js";

  let { recipe, v } = $props();
</script>

<div class="altar">
  <div class="col left">
    <Swap key={v.key}>
      <div class="stack">
        {#each v.boosts as boost, i (boost.id)}
          <Socket thing={boost} note={v.boostNote(boost)} value={v.boosted(i)} max={v.room(i)} onchange={(n) => v.boost(i, n)} />
        {/each}
      </div>
    </Swap>
  </div>
  <div class="ringbox">
    <Ring base={v.base} more={(v.chance ?? 0) - (v.base ?? 0)} due={!!v.guarantee?.due} run={v.run} outcome={v.result?.outcome ?? null}>
      <Swap key={recipe.index} class="face"><Thing thing={v.face} srcs={recipePictures(recipe, ui.images)} eager /></Swap>
    </Ring>
  </div>
  <div class="col">
    <Swap key={v.key}>
      <div class="stack">
        {#each v.protects as protect, i (protect.id)}
          <Socket thing={protect} note={v.protectNote(protect)} toggle on={v.isProtected(i)} disabled={!v.canProtect(i)} onchange={() => v.protect(i)} />
        {/each}
      </div>
    </Swap>
  </div>
</div>

<style>
  .altar {
    flex-shrink: 0;
    width: 100%;
    height: var(--altar);
    display: grid;
    grid-template-columns: calc(98 * var(--u)) minmax(0, 1fr) calc(98 * var(--u));
    align-items: center;
    justify-items: center;
  }
  .col {
    width: 100%;
    max-height: 100%;
    overflow-y: auto;
  }
  .stack {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .ringbox :global(.ring) {
    width: var(--ring);
    height: var(--ring);
  }
  .ringbox :global(.face) {
    width: 100%;
    height: 100%;
  }
</style>
