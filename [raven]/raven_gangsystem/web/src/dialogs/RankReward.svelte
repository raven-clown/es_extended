<script>
  import GoodsEdit from "../components/GoodsEdit.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, goodDraft, goodsOf } from "../lib/logic.js";

  // Something to win apart from the places
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, holder } = dialog;
  let rows = $state([goodDraft()]);
  let player = $state("");
  let reason = $state("");

  const goods = $derived(goodsOf(rows));
  const id = $derived(/^\d{1,5}$/.test(player.trim()) ? Number(player) : 0);
  const ready = $derived(!!goods && reason.trim() !== "" && (!!holder || id > 0));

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
<div class="fields scroll">
  {#if !holder}
    <div>
      <div class="label">{t.rank_player}</div>
      <label class="field id"><input type="text" inputmode="numeric" maxlength="5" bind:value={player} /></label>
    </div>
  {/if}
  <GoodsEdit bind:rows />
  <div>
    <div class="label">{t.rank_reason}</div>
    <label class="field"><input type="text" maxlength={app.config.ranking.reason} spellcheck="false" bind:value={reason} onkeydown={(e) => e.key === "Enter" && run()} /></label>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={run}>{t.rank_reward_go}</button>
</div>

<style>
  .id {
    width: 21rem;
  }
</style>
