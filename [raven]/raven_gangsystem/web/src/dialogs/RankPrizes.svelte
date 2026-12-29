<script>
  import { onMount } from "svelte";
  import GoodRows from "../components/GoodRows.svelte";
  import Icon from "../components/Icon.svelte";
  import Picker from "../components/Picker.svelte";
  import { app } from "../lib/store.svelte.js";
  import { digitsOf, fill, goodDraft, limitText, pickGood, placeText, prizesOf, roomFor } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // What the places of a board win, set in the game: a place on the left, the things for it on the right
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, label } = dialog;
  let data = $state.raw(null);
  let rows = $state([]);
  let active = $state(0);
  let made = 0;

  const draft = (entry) => ({ id: made++, from: String(entry.from), to: String(entry.to), goods: entry.goods.map(goodDraft) });

  onMount(async () => {
    const answer = await app.look("prizes", board);
    if (!answer) return;
    data = answer;
    rows = answer.prizes.filter((entry) => entry.goods.length > 0).map(draft);
    if (rows.length === 0) rows = [draft({ from: 1, to: 1, goods: [] })];
    active = rows[0].id;
  });

  const list = $derived(prizesOf(rows, app.config.ranking.places));
  const now = $derived(rows.find((row) => row.id === active) || null);
  const room = $derived(roomFor(rows, now, app.config.ranking));
  const title = $derived(now ? fill(t.rank_pick_for, { place: placeText({ from: now.from || "?", to: now.to || now.from || "?" }, t) }) : t.rank_pick_place);

  function add() {
    app.sound();
    const next = Math.max(0, ...rows.map((row) => Number(row.to) || Number(row.from) || 0)) + 1;
    const row = draft({ from: next, to: next, goods: [] });
    rows.push(row);
    active = row.id;
  }

  function drop(i) {
    app.sound();
    const [gone] = rows.splice(i, 1);
    if (gone.id === active) active = rows[Math.min(i, rows.length - 1)]?.id ?? null;
  }

  async function save(given) {
    if (!(await app.act("o_prizes", board, given))) return;
    app.rankTurn++;
    if (app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.rank_prizes_title, { name: label })}</h2>
<p class="text">{data ? (!list ? t.rank_prizes_wrong : data.set ? t.rank_prizes_mine : t.rank_prizes_config) : t.loading} {data?.limits && list ? fill(t.rank_prizes_limit, { limits: limitText(data.limits, t, t.date_locale) }) : ""}</p>
<div class="both">
  <div class="scroll">
    {#each rows as row, i (row.id)}
      <div class="entry" class:active={row.id === active} role="group" in:fade onpointerdown={() => (active = row.id)} onfocusin={() => (active = row.id)}>
        <div class="places">
          <span class="word">{t.rank_prizes_from}</span>
          <label class="field"><input type="text" inputmode="numeric" maxlength="3" aria-label={t.rank_prizes_from} value={row.from} oninput={(e) => (e.currentTarget.value = row.from = digitsOf(e.currentTarget.value, 3))} /></label>
          <span class="muted">{t.rank_prizes_to}</span>
          <label class="field"><input type="text" inputmode="numeric" maxlength="3" aria-label={t.rank_prizes_to} value={row.to} oninput={(e) => (e.currentTarget.value = row.to = digitsOf(e.currentTarget.value, 3))} /></label>
          <button type="button" class="btn slim" onclick={(e) => (e.stopPropagation(), drop(i))}>{t.rank_thing_remove}</button>
        </div>
        <GoodRows bind:rows={row.goods} />
        {#if row.goods.length === 0}<p class="none muted">{t.rank_pick_none}</p>{/if}
      </div>
    {/each}
    {#if data}<button type="button" class="btn slim" onclick={add}><Icon name="plus" />{t.rank_prizes_add}</button>{/if}
  </div>
  <Picker {title} rows={now?.goods || []} limits={data?.limits} {room} off={!now} onpick={(good) => (now.goods = pickGood(now.goods, good, room))} />
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  {#if data?.set}<button type="button" class="btn" disabled={app.busy} onclick={() => save(false)}>{t.rank_prizes_back}</button>{/if}
  <button type="button" class="btn main-one" disabled={!data || !list || app.busy} onclick={() => save(list)}>{t.save}</button>
</div>

<style>
  .both {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 62rem;
    gap: 2rem;
    height: 56rem;
    margin-top: 1.8rem;
  }

  .entry {
    position: relative;
    display: grid;
    gap: 1rem;
    margin-bottom: 1rem;
    padding: 1.4rem;
    border-radius: 1.6rem;
    background: var(--card);
    box-shadow: var(--rim);
  }

  .entry::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 0 0 0.15rem var(--accent);
    opacity: 0;
    transition: opacity var(--fast) var(--ease);
    pointer-events: none;
  }

  .active::after {
    opacity: 1;
  }

  .places {
    display: flex;
    align-items: center;
    gap: 1rem;
  }

  .word {
    font: 600 1.7rem var(--font-ui);
  }

  .places .field {
    width: 6.4rem;
    height: 4rem;
    padding: 0 0.8rem;
  }

  .places input {
    text-align: center;
  }

  .places .btn {
    margin-left: auto;
  }

  .none {
    padding: 0.8rem 0;
  }
</style>
