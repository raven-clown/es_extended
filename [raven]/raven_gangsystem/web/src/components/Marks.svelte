<script>
  import { app } from "../lib/store.svelte.js";
  import { protectText } from "../lib/logic.js";

  let { gang, mine = false } = $props();

  const t = $derived(app.t);
  const marks = $derived((gang.marks || []).map((name) => app.config.marks.find((m) => m.name === name)).filter(Boolean));
</script>

{#if mine || gang.protect || marks.length > 0}
  <div class="marks">
    {#if mine}<span class="mark">{t.mine_mark}</span>{/if}
    {#each marks as mark (mark.name)}<span class="mark {mark.color}">{mark.label}</span>{/each}
    {#if gang.protect}<span class="mark accent">{protectText(gang.protect, app.now, t)}</span>{/if}
  </div>
{/if}
