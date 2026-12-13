<script>
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import { t, date, errorText } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";
  import { tip } from "../lib/tip.js";

  let { license, say } = $props();

  let rows = $state(null);
  let busy = $state(false);

  async function load() {
    busy = true;
    const res = await call("shots", { license });
    busy = false;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    rows = res.rows;
  }

  async function view(s) {
    shared.shots[license] = {};
    const res = await call("shotView", { license, name: s.name });
    if (!res || !res.ok) shared.shots[license] = { error: errorText(res?.error) };
  }
</script>

<div>
  <div class="sec"><span class="cap">{t("photos")}</span><span class="rule"></span></div>
  {#if rows === null}
    <button class="btn small" disabled={busy} onclick={load}><Icon name="camera" size={12} />{t("photosLoad")}</button>
  {:else if rows.length === 0}
    <p class="hint">{t("photosNone")}</p>
  {:else}
    <div class="chiprow" style="gap: calc(6 * var(--u))">
      {#each rows as s (s.name)}
        <button class="btn small" onclick={() => view(s)} use:tip={s.by ? t("photoBy", s.by) : ""}><Icon name="camera" size={12} />{date(s.time)}</button>
      {/each}
    </div>
  {/if}
</div>
