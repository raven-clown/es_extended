<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import Skel from "./Skel.svelte";
  import { call } from "../lib/nui.js";
  import Seg from "./Seg.svelte";
  import { t, date, duration, errorText } from "../lib/i18n.js";
  import { flipMotion, cardIn, cardOut } from "../lib/motion.js";
  import { live as shared } from "../lib/state.svelte.js";

  let { ctx, onpick, version, active = true } = $props();
  let rows = $state(null);
  let error = $state("");
  let lastError = $state("");

  $effect(() => {
    if (error) lastError = error;
  });
  let loading = $state(false);

  $effect(() => {
    version;
    untrack(load);
  });

  let wasActive = untrack(() => active);
  $effect(() => {
    if (active && !wasActive && rows) untrack(load);
    wasActive = active;
  });

  let hours = $state(null);
  let days = $state(7);

  async function load() {
    loading = true;
    const res = await call("staffList");
    loading = false;
    if (res && res.ok) {
      rows = res.rows;
      error = "";
    } else {
      error = errorText(res?.error);
      if (rows === null) rows = [];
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
  <div class="panel pad col" style="flex: 1">
    <div class="sec">
      <span class="cap title">{t("staffList")}</span>
      <span class="updating" class:on={loading && rows !== null}><i class="pulse"></i>{t("updating")}</span>
      <span class="rule"></span>
      <span class="cap">{t("dutyWindow")}</span>
      <div style="width: calc(220 * var(--u))">
        <Seg options={[{ value: 1, label: t("days1") }, { value: 7, label: t("days7") }, { value: 30, label: t("days30") }]} bind:value={days} onchange={loadHours} />
      </div>
    </div>
    <div class="t-acc" data-open={error ? "true" : "false"}>
      <div class="t-acc-panel">
        <div class="t-acc-panel-inner">
          <div style="padding-bottom: calc(10 * var(--u))"><div class="err">{error || lastError}</div></div>
        </div>
      </div>
    </div>
    <Skel ready={rows !== null} count={6} height={54}>
      {#if rows && rows.length === 0}
        <div class="empty"><span class="ring"><Icon name="crown" size={22} /></span>{t("staffEmpty")}</div>
      {:else if rows}
        <div class="rows" style="padding: calc(1 * var(--u))">
          {#each rows as r (r.license)}
            <div class="srow" animate:flip={flipMotion} in:cardIn out:cardOut>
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
    </Skel>
  </div>
</div>
