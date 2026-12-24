<script>
  import { app } from "../lib/store.svelte.js";
  import { fill, rateOf } from "../lib/logic.js";

  // Win rate and the last results, a press shows them one by one
  let { gang, slim = false } = $props();

  const t = $derived(app.t);
  const RESULTS = { w: "won", l: "lost", d: "draw", c: "cancelled" };
  const record = $derived(gang.record);
  const rate = $derived(rateOf(app.config, record));
  const count = $derived(record && fill(t.rate_count, record) + (record.draw > 0 ? fill(t.rate_draws, record) : ""));
</script>

{#if app.on("winrate", gang)}
  {#if record}
    <button type="button" class="box rate" class:slim title={slim ? count : null} onclick={() => app.ask({ kind: "results", gang })}>
      <span class="share">{rate === null ? "" : `${rate}%`}<small>{t.rate}</small></span>
      <span class="runs" aria-hidden="true">
        {#each record.last as letter, i (i)}<i class={RESULTS[letter]} title={t[`result_${RESULTS[letter]}`]}></i>{/each}
      </span>
      {#if !slim}
        <small class="sum">{count}{app.config.story.rateDays > 0 ? ` ${fill(t.rate_days, { days: app.config.story.rateDays })}` : ""}</small>
      {/if}
    </button>
  {:else if !slim}
    <div class="box rate"><span class="share"><small>{t.rate}</small></span><small>{t.rate_none}</small></div>
  {/if}
{/if}
