<script>
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import { t, date, errorText } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { ctx, onpick, version } = $props();
  let rows = $state(null);
  let error = $state("");

  $effect(() => {
    version;
    load();
  });

  async function load() {
    const res = await call("staffList");
    if (res && res.ok) {
      rows = res.rows;
      error = "";
    } else {
      error = errorText(res?.error);
    }
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: 1">
    <div class="sec"><span class="cap">{t("staffList")}</span><span class="rule"></span>{#if rows}<span class="cap">{rows.length}</span>{/if}</div>
    {#if error}
      <div class="err">{error}</div>
    {:else if rows === null}
      <p class="hint">{t("loading")}</p>
    {:else if rows.length === 0}
      <div class="empty"><span class="ring"><Icon name="crown" size={22} /></span>{t("staffEmpty")}</div>
    {:else}
      <div class="rows">
        {#each rows as r (r.license)}
          <div class="srow">
            <Avatar url={shared.avatars[r.license] ?? r.avatar} name={r.name ?? "?"} size={36} live={Boolean(r.online)} />
            <span class="who">
              <span class="n">{r.name ?? r.license}{#if r.license === ctx.me.license}<span class="muted"> ({t("you")})</span>{/if}</span>
              <span class="c">{t("added", date(r.added).slice(0, 10))}</span>
            </span>
            {#if r.online}<span class="idtag">{r.online}</span>{:else}<span class="pill mute">{t("offline")}</span>{/if}
            <span class="pill">{r.label}</span>
            <button class="btn small" onclick={() => onpick(r.license)}>{t("open")}</button>
          </div>
        {/each}
      </div>
    {/if}
  </div>
</div>
