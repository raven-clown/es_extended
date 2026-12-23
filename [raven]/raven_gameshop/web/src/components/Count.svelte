<script>
  import Stepper from "./Stepper.svelte";
  import { t, ui } from "../lib/state.svelte.js";
  import { busy, game, most, paidFor } from "../lib/game.svelte.js";
  import { num } from "../lib/format.js";

  let { width = 190 } = $props();

  const top = $derived(Math.max(1, most()));
  const shown = $derived(ui.set.most > 1 && !paidFor() && !(ui.state.waiting > 0));

  $effect(() => {
    if (!busy() && game.count > top) game.count = top;
  });
</script>

{#if shown}
  <div class="count" style="width:calc({width} * var(--u))"><Stepper bind:value={game.count} min={1} max={top} disabled={busy() || most() < 1} maxLabel={t("max")} format={num} /></div>
{/if}
