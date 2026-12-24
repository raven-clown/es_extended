<script>
  import Tabs from "./Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { byText, deedNote, deedText } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // The history of one gang, or without gang the log of the council
  let { gang = null } = $props();

  const t = $derived(app.t);
  let group = $state("all");
  let rows = $state.raw([]);
  let more = $state(false);
  let ready = $state(false);
  let turn = 0;

  const groups = $derived([{ id: "all", label: t.history_all }, ...app.config.groups.map((id) => ({ id, label: t[`history_${id}`] || id }))]);

  async function read(before) {
    const mine = ++turn;
    const page = gang ? await app.look("history", gang, group === "all" ? null : group, before) : await app.look("log", before);
    if (mine !== turn) return;
    ready = true;
    if (!page) return;
    rows = before ? [...rows, ...page.rows] : page.rows;
    more = page.more;
  }

  $effect(() => {
    gang;
    group;
    read(null);
  });
</script>

{#if gang}
  <div class="bar"><Tabs items={groups} value={group} onchange={(id) => (group = id)} /></div>
{/if}
<div class="scroll lines">
  {#each rows as row (row.id)}
    <div class="deed" class:wide={!gang} in:fade>
      <span class="muted">{app.dates.stamp(row.at)}</span>
      {#if !gang}<span class="tagged" title={row.gang}>{row.tag || ""}</span>{/if}
      <span class="cut">{deedText(app.config, row, t, app.dates)} {#if deedNote(app.config, row)}<small class="muted">{deedNote(app.config, row)}</small>{/if}</span>
      <span class="muted cut end">{byText(row, t)}</span>
    </div>
  {:else}
    <p class="empty">{ready ? t.history_empty : ""}</p>
  {/each}
  {#if more}
    <button type="button" class="btn slim" onclick={() => read(rows[rows.length - 1].id)}>{t.more}</button>
  {/if}
</div>
