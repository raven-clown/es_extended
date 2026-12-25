<script>
  import { onMount } from "svelte";
  import GoodsEdit from "../components/GoodsEdit.svelte";
  import Icon from "../components/Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, goodDraft, limitText, prizesOf } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // What the places of a board win, set in the game
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, label } = dialog;
  let data = $state.raw(null);
  let rows = $state([]);

  const draft = (entry) => ({ from: String(entry.from), to: String(entry.to), goods: entry.goods.map(goodDraft) });

  onMount(async () => {
    const answer = await app.look("prizes", board);
    if (!answer) return;
    data = answer;
    rows = answer.prizes.filter((entry) => entry.goods.length > 0).map(draft);
  });

  const list = $derived(prizesOf(rows, app.config.ranking.places));

  function add() {
    app.sound();
    const next = Math.max(0, ...rows.map((row) => Number(row.to) || Number(row.from) || 0)) + 1;
    rows.push(draft({ from: next, to: next, goods: [{}] }));
  }

  async function save(given) {
    if (!(await app.act("o_prizes", board, given))) return;
    app.rankTurn++;
    if (app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.rank_prizes_title, { name: label })}</h2>
<p class="text">{data ? (data.set ? t.rank_prizes_mine : t.rank_prizes_config) : t.loading} {data?.limits ? fill(t.rank_prizes_limit, { limits: limitText(data.limits, t, t.date_locale) }) : ""}</p>
<div class="scroll">
  {#each rows as row, i (row)}
    <div class="entry" in:fade>
      <div class="places">
        <div class="label">{t.rank_prizes_from}</div>
        <div class="span">
          <label class="field"><input type="text" inputmode="numeric" maxlength="3" bind:value={row.from} /></label>
          <span class="muted">{t.rank_prizes_to}</span>
          <label class="field"><input type="text" inputmode="numeric" maxlength="3" bind:value={row.to} /></label>
        </div>
        <button type="button" class="btn slim" onclick={() => (app.sound(), rows.splice(i, 1))}>{t.rank_thing_remove}</button>
      </div>
      <GoodsEdit bind:rows={row.goods} />
    </div>
  {/each}
  {#if data}<button type="button" class="btn slim add" onclick={add}><Icon name="plus" />{t.rank_prizes_add}</button>{/if}
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  {#if data?.set}<button type="button" class="btn" disabled={app.busy} onclick={() => save(false)}>{t.rank_prizes_back}</button>{/if}
  <button type="button" class="btn main-one" disabled={!data || !list || app.busy} onclick={() => save(list)}>{t.save}</button>
</div>

<style>
  .scroll {
    flex: none;
    height: 52rem;
    margin-top: 1.6rem;
  }

  .entry {
    display: grid;
    grid-template-columns: 21rem minmax(0, 1fr);
    gap: 2.4rem;
    padding: 1.8rem 0;
    border-top: 1px solid var(--line);
  }

  .span {
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    gap: 0.9rem;
    margin-bottom: 0.9rem;
  }

  .span .field {
    height: 4.4rem;
    padding: 0 0.8rem;
  }

  .span input {
    text-align: center;
  }

  .add {
    margin-top: 1rem;
  }
</style>
