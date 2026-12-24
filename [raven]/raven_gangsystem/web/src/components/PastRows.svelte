<script>
  import Badge from "./Badge.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  let { rows } = $props();

  const t = $derived(app.t);
</script>

{#each rows as row, i (i)}
  <div class="row past">
    <Badge gang={row} size={48} />
    <div class="cut">
      <div class="cut">{row.name}</div>
      <small>{fill(t.past_range, { from: app.dates.full(row.joined), to: app.dates.full(row.left) })}</small>
    </div>
    <div class="end">
      <div>{t[`why_${app.config.whys[row.why - 1]}`] || ""}</div>
      {#if row.reason}<small class="wrap">{row.reason}</small>{/if}
    </div>
  </div>
{/each}
