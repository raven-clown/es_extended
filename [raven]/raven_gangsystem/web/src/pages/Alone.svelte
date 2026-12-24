<script>
  import { onMount } from "svelte";
  import Icon from "../components/Icon.svelte";
  import PastRows from "../components/PastRows.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // Somebody without a gang
  const t = $derived(app.t);
  let past = $state.raw([]);

  onMount(async () => {
    if (!app.on("profile")) return;
    const answer = await app.look("past", "me", null);
    if (answer) past = answer.rows;
  });
</script>

<div class="alone">
  <h2>{t.no_gang_title}</h2>
  {#if app.wait}
    <p class="muted">{fill(t.no_gang_wait, { date: app.dates.stamp(app.wait.till) })}</p>
  {:else if app.on("invite")}
    <p class="muted">{t.no_gang_text}</p>
  {/if}
  {#if app.create && !app.viewOnly && !app.wait}
    <button type="button" class="btn main-one" onclick={() => app.ask({ kind: "create" })}><Icon name="plus" />{t.found}</button>
  {/if}
  {#if past.length > 0}
    <div class="scroll lines"><PastRows rows={past} /></div>
  {/if}
</div>
