<script>
  import Search from "../components/Search.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, matches, office } from "../lib/logic.js";

  let { shown = true } = $props();

  const t = $derived(app.t);
  let query = $state("");
  let rows = $state.raw(null);

  const found = $derived((rows || []).filter((w) => w.till > app.now && matches(query, w.name, w.gang, w.tag)));
  const clear = $derived(!app.viewOnly && office(app.config, app.council, "wait"));

  $effect(() => {
    app.turn;
    if (shown) app.look("waits").then((answer) => (rows = answer || rows || []));
  });

  async function end(key) {
    if (await app.act("o_wait", key)) app.turn++;
  }

  const openPast = (w) => app.ask({ kind: "past", what: "wait", id: w.key, name: w.name });
</script>

{#if rows?.length > 0}
  <div class="bar"><Search bind:value={query} hint={t.search_waits} /></div>
{/if}
<div class="scroll lines">
  {#each found as w (w.key)}
    <div class="row waiting">
      <div class="cut">{w.name}<small class="cut">{[t[`why_${app.config.whys[w.why - 1]}`], w.gang].filter(Boolean).join(", ")}</small></div>
      <span class="muted">{fill(t.wait_until, { date: app.dates.stamp(w.till) })}</span>
      <div class="ends">
        {#if app.on("profile")}<button type="button" class="btn slim" onclick={() => openPast(w)}>{t.profile}</button>{/if}
        {#if clear}<button type="button" class="btn slim" disabled={app.busy} onclick={() => end(w.key)}>{t.wait_clear}</button>{/if}
      </div>
    </div>
  {:else}
    <p class="empty">{rows ? t.waits_empty : t.loading}</p>
  {/each}
</div>

<style>
  .waiting {
    grid-template-columns: minmax(0, 1fr) 30rem auto;
    min-height: 7rem;
  }

  .ends {
    display: flex;
    gap: 1rem;
  }
</style>
