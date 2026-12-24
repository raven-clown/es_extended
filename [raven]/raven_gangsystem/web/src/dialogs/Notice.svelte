<script>
  import { app } from "../lib/store.svelte.js";

  let { dialog } = $props();

  const t = $derived(app.t);
  const before = dialog.gang.notice?.text || "";
  let text = $state(before);

  async function save(value) {
    if ((await app.act("notice", dialog.gang.id, value)) && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{t.notice}</h2>
<div class="fields">
  <label class="field area"><textarea maxlength={app.config.notice} placeholder={t.notice_empty} bind:value={text}></textarea></label>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  {#if before}<button type="button" class="btn bad" disabled={app.busy} onclick={() => save("")}>{t.notice_remove}</button>{/if}
  <button type="button" class="btn main-one" disabled={app.busy || !text.trim() || text.trim() === before} onclick={() => save(text.trim())}>{t.save}</button>
</div>
