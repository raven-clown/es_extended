<script>
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import Seg from "./Seg.svelte";
  import { t, date, duration, errorText } from "../lib/i18n.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { ctx, onpick, version } = $props();
  let rows = $state(null);
  let error = $state("");

  $effect(() => {
    version;
    load();
  });

  let hours = $state(null);
  let days = $state(7);

  async function load() {
    const res = await call("staffList");
    if (res && res.ok) {
      rows = res.rows;
      error = "";
    } else {
      error = errorText(res?.error);
    }
    loadHours();
  }

  async function loadHours() {
    const res = await call("dutyHours", { days });
    if (res && res.ok) hours = res;
  }

  function spent(license) {
    const s = hours?.totals?.[license] ?? 0;
    return s > 0 ? duration(s) : t("dutyNone");
  }
</script>

<div class="view">
  <div class="panel pad scroll" style="flex: 1">
    <div class="sec">
      <span class="cap">{t("staffList")}</span><span class="rule"></span>
      <span class="cap">{t("dutyWindow")}</span>
      <Seg options={[{ value: 1, label: t("days1") }, { value: 7, label: t("days7") }, { value: 30, label: t("days30") }]} bind:value={days} onchange={loadHours} />
    </div>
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
            <span class="who" style="flex: 1">
              <span class="n">{r.name ?? r.license}{#if r.license === ctx.me.license}<span class="muted" style="margin-left: calc(5 * var(--u))">({t("you")})</span>{/if}</span>
              <span class="c">{t("added", date(r.added).slice(0, 10))}, {t("dutySpent", spent(r.license))}</span>
            </span>
            {#if hours?.on?.[r.license]}<span class="pill ok">{t("onDuty")}</span>{/if}
            {#if r.online}<span class="idtag">{r.online}</span>{:else}<span class="pill mute">{t("offline")}</span>{/if}
            <span class="pill">{r.label}</span>
            <button class="btn small" onclick={() => onpick(r.license)}>{t("open")}</button>
          </div>
        {/each}
      </div>
    {/if}
  </div>
</div>
