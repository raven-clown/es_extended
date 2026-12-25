<script>
  import { onMount } from "svelte";
  import GoodRows from "../components/GoodRows.svelte";
  import Picker from "../components/Picker.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, goodsOf, limitText, pickGood } from "../lib/logic.js";

  // Something to win apart from the places
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, holder } = dialog;
  let rows = $state([]);
  let player = $state("");
  let reason = $state("");
  let limits = $state.raw(null);

  const goods = $derived(goodsOf(rows));
  const id = $derived(/^\d{1,5}$/.test(player.trim()) ? Number(player) : 0);
  const ready = $derived(!!goods && reason.trim() !== "" && (!!holder || id > 0));

  onMount(async () => {
    limits = (await app.look("prizes", board))?.limits || null;
  });

  async function run() {
    if (!ready || app.busy) return;
    const given = { goods, reason: reason.trim() };
    if (holder) given.id = holder.id;
    else given.player = id;
    if (!(await app.act("o_reward", board, given))) return;
    app.rankTurn++;
    if (app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{holder ? fill(t.rank_reward_title, { name: holder.name }) : t.rank_reward}</h2>
{#if !app.admin}<p class="text">{limits ? fill(t.rank_prizes_limit, { limits: limitText(limits, t, t.date_locale) }) : t.loading}</p>{/if}
<div class="both">
  <div class="left">
    {#if !holder}
      <div>
        <div class="label">{t.rank_player}</div>
        <label class="field id"><input type="text" inputmode="numeric" maxlength="5" bind:value={player} /></label>
      </div>
    {/if}
    <div>
      <div class="label">{t.rank_reason}</div>
      <label class="field"><input type="text" maxlength={app.config.ranking.reason} spellcheck="false" bind:value={reason} onkeydown={(e) => e.key === "Enter" && run()} /></label>
    </div>
    <div class="scroll goods">
      <GoodRows bind:rows />
      {#if rows.length === 0}<p class="muted">{t.rank_pick_none}</p>{/if}
    </div>
  </div>
  <Picker title={t.rank_pick_reward} {rows} {limits} room={app.config.ranking.things} onpick={(good) => (rows = pickGood(rows, good, app.config.ranking.things))} />
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={run}>{t.rank_reward_go}</button>
</div>

<style>
  .both {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 62rem;
    gap: 2rem;
    height: 50rem;
    margin-top: 1.8rem;
  }

  .left {
    display: flex;
    flex-direction: column;
    gap: 1.6rem;
    min-height: 0;
  }

  .goods {
    display: grid;
    align-content: start;
    gap: 1rem;
  }

  .id {
    width: 21rem;
  }
</style>
