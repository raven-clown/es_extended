<script>
  import Segmented from "./Segmented.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { act } from "../lib/game.svelte.js";
  import { sideways } from "../lib/scroll.js";

  const items = $derived(ui.tabs.map((tab) => ({ name: tab.index, label: tab.label, icon: tab.icon })));
</script>

{#if items.length > 1}
  <div class="tabs" use:sideways><Segmented {items} value={ui.tab} onchange={(index) => act.tab(index)} /></div>
{/if}

<style>
  .tabs {
    display: flex;
    max-width: 100%;
    overflow-x: auto;
  }
</style>
