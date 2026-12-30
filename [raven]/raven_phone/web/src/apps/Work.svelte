<script>
  import { onMount } from "svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { fold } from "../lib/motion.js";
  import { can, phone, t } from "../lib/phone.svelte.js";
  import { untilText } from "../lib/plans.svelte.js";
  import { HIDDEN, OFF, PARTS, SILENT, STILL, isLocked, saysOf } from "../lib/work.js";
  import { breakEnds, loadWork, myServices, rowBits, setRow, takeBreak, work } from "../lib/work.svelte.js";

  let { onback } = $props();
  onMount(loadWork);

  const shakes = phone.cfg.vibrate.enable;
  const partsOf = (row) => (row.parts || Object.keys(PARTS)).filter((name) => name !== "vibration" || shakes);
  const own = $derived([
    phone.cfg.calls.enable && myServices().some((s) => s.call) && { key: "call", icon: "phone", label: t("work_call"), text: t("work_call_text") },
    ...(can("requests") && myServices().some((s) => s.write) ? [
      { key: "new", icon: "chat", label: t("work_new"), text: t("work_new_text") },
      { key: "mine", icon: "reply", label: t("work_mine"), text: t("work_mine_text") },
      { key: "others", icon: "people", label: t("work_others"), text: t("work_others_text") },
    ] : []),
  ].filter(Boolean));
  const groups = $derived([{ service: null, rows: own }, ...(work.extra || [])].filter((g) => g.rows.length));

  let one = $state(null);
  const ends = $derived(breakEnds());
  const locked = (row) => isLocked(phone.cfg.work, row.key);
  const says = (row) => (locked(row) ? t("work_always") : t(saysOf(rowBits(row.key), partsOf(row))));
  const bits = $derived(one ? rowBits(one.key) : 0);
  const parts = $derived(one ? partsOf(one) : []);
  const flip = (bit) => setRow(one.key, bits ^ bit);
  const SIGNS = [["sound", SILENT, "vol", "work_sound"], ["vibration", STILL, "buzz", "work_vibration"], ["banner", HIDDEN, "size", "work_banner"]];
</script>

<Page title={t("work_title")} {onback}>
  <div class="group"><Row icon="moon" label={t("work_break")} text={ends ? (phone.cfg.work.quiet ? t("quiet_until", untilText(ends * 1000)) : t("work_break_on")) : phone.cfg.work.quiet ? t("work_break_text", phone.cfg.work.quiet) : t("work_break_ever")} on={ends > 0} onclick={() => takeBreak(!ends)} /></div>
  <p class="hint">{t("work_hint")}</p>
  {#if !work.known || !work.extra}<div class="wait"><Skeleton rows={4} height={62} /></div>
  {:else}
    {#each groups as g (g.service)}
      {#if g.service}<p class="lead">{t(`service_${g.service}`)}</p>{/if}
      <div class="group" class:top={!g.service}>
        {#each g.rows as row (row.key)}<Row icon={row.icon || null} label={row.label} text={row.text || ""} value={says(row)} go={!locked(row)} onclick={locked(row) ? null : () => (one = row)} />{/each}
      </div>
    {/each}
  {/if}
</Page>

{#if one}
  <Page title={one.label} onback={() => (one = null)}>
    <div class="group"><Row icon="bell" label={t("notice_allow")} on={!(bits & OFF)} onclick={() => flip(OFF)} /></div>
    {#if !(bits & OFF)}
      <div class="group" transition:fold={{}}>
        {#each SIGNS.filter(([name]) => parts.includes(name)) as [name, bit, icon, label] (name)}<Row {icon} label={t(label)} text={name === "banner" ? t("notice_banner_text") : ""} on={!(bits & bit)} onclick={() => flip(bit)} />{/each}
      </div>
    {/if}
    <p class="hint">{t(bits & OFF ? "work_off_text" : "work_on_text")}</p>
  </Page>
{/if}

<style>
  .group + .group,
  .top,
  .wait {
    margin-top: 16px;
  }
</style>
