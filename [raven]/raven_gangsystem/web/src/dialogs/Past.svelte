<script>
  import { onMount } from "svelte";
  import PastRows from "../components/PastRows.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, office } from "../lib/logic.js";

  // The gangs of one player: what is "me", "member", "player" or "wait"
  let { dialog } = $props();

  const t = $derived(app.t);
  let data = $state.raw(null);

  onMount(async () => {
    data = await app.look("past", dialog.what, dialog.id);
    if (!data && app.dialog === dialog) app.dialog = null;
  });

  const clear = $derived(data?.wait && !app.viewOnly && office(app.config, app.council, "wait"));

  async function end() {
    if (!(await app.act("o_wait", data.wait.key))) return;
    app.turn++;
    data = { ...data, wait: null };
  }

  function leave() {
    if (dialog.from) app.ask(dialog.from);
    else app.back();
  }
</script>

<h2>{data?.name || dialog.name}</h2>
{#if data}
  {#each data.now as gang (gang.name)}
    <p class="text">{fill(t.past_now, { gang: gang.name, date: app.dates.full(gang.joined) })}, {gang.rank}</p>
  {:else}
    <p class="text">{t.past_no_gang}</p>
  {/each}
  {#if data.wait}<p class="text">{fill(t.wait_until, { date: app.dates.stamp(data.wait.till) })}</p>{/if}
  <div class="scroll list">
    <div class="label">{t.past_title}</div>
    <PastRows rows={data.rows} />
    {#if data.rows.length === 0}<p class="muted">{t.past_none}</p>{/if}
  </div>
{:else}
  <p class="text">{t.loading}</p>
{/if}
<div class="ends">
  <button type="button" class="btn" onclick={leave}>{dialog.from ? t.back : t.close}</button>
  {#if clear}<button type="button" class="btn" disabled={app.busy} onclick={end}>{t.wait_clear}</button>{/if}
</div>

<style>
  .list {
    margin-top: 2rem;
  }
</style>
