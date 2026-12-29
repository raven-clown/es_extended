<script>
  import Tabs from "../components/Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // Points back to zero: a whole board or one line of it. The button has to be pressed twice
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, label, month, holder } = dialog;
  const { groups, reason: longest } = app.config.ranking;
  let span = $state("month");
  let group = $state(null);
  let reason = $state("");
  let sure = $state(false);

  const ready = $derived(reason.trim() !== "");

  function set(change) {
    app.sound();
    sure = false;
    change();
  }

  async function run() {
    if (!ready || app.busy) return;
    if (!sure) return set(() => (sure = true));
    const given = { ever: span === "ever", reason: reason.trim() };
    if (group) given.group = group;
    if (holder) given.id = holder.id;
    if (!(await app.act("o_reset", board, given))) return (sure = false);
    app.rankTurn++;
    if (app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{holder ? fill(t.rank_reset_title, { name: holder.name }) : fill(t.rank_reset_title_all, { name: label })}</h2>
<div class="texts">
  {#each ["month", "ever"] as id (id)}
    <p class="text" class:open={id === span}>{fill(t[`rank_reset_text_${id}`], { month: app.dates.month(month) })}</p>
  {/each}
</div>
<div class="fields">
  <Tabs items={[{ id: "month", label: t.rank_reset_month }, { id: "ever", label: t.rank_reset_ever }]} value={span} onchange={(id) => set(() => (span = id))} wide />
  {#if groups.length > 1}
    <div>
      <div class="label">{t.rank_reset_what}</div>
      <div class="picks">
        <button type="button" class="pick" class:chosen={!group} onclick={() => set(() => (group = null))}>{t.rank_all}</button>
        {#each groups as one (one.name)}
          <button type="button" class="pick" class:chosen={one.name === group} onclick={() => set(() => (group = one.name))}>{one.label}</button>
        {/each}
      </div>
    </div>
  {/if}
  <div>
    <div class="label">{t.rank_reason}</div>
    <label class="field"><input type="text" maxlength={longest} spellcheck="false" bind:value={reason} oninput={() => (sure = false)} /></label>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn bad" class:sure disabled={!ready || app.busy} onclick={run}>{sure ? t.rank_reset_sure : t.rank_reset}</button>
</div>

<style>
  .texts {
    display: grid;
  }

  .texts .text {
    grid-area: 1 / 1;
    opacity: 0;
    transition: opacity var(--slow) var(--ease);
  }

  .texts .open {
    opacity: 1;
  }

  .sure {
    color: #fff;
    background: linear-gradient(180deg, rgba(var(--own), 0.3), rgba(var(--own), 0.6)), #080b12;
  }
</style>
