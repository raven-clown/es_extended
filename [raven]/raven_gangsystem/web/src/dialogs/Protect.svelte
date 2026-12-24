<script>
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  let { dialog } = $props();

  const STEPS = [1, 3, 7, 14, 30, 90];
  const t = $derived(app.t);
  const { gang } = dialog;

  async function set(days) {
    const till = days ? app.now + days * 86400 : false;
    if ((await app.act("o_protect", gang.id, till)) && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.protect_title, { gang: gang.name })}</h2>
<p class="text">{gang.protect ? `${t.board_protected} ${app.dates.stamp(gang.protect)}` : t.protect_none}</p>
<div class="fields">
  <div class="steps">
    {#each STEPS as days (days)}
      <button type="button" class="btn" disabled={app.busy} onclick={() => set(days)}>{fill(t.protect_days, { days })}</button>
    {/each}
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  {#if gang.protect}<button type="button" class="btn bad" disabled={app.busy} onclick={() => set(null)}>{t.protect_end}</button>{/if}
</div>

<style>
  .steps {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 1rem;
  }
</style>
