<script>
  import { onMount } from "svelte";
  import Badge from "../components/Badge.svelte";
  import Icon from "../components/Icon.svelte";
  import Search from "../components/Search.svelte";
  import Tabs from "../components/Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { PEOPLE, amountOf, boardsOf, faceOf, fill, hasPrizes, holdersOf, matches, office, toneOf } from "../lib/logic.js";
  import { fade, rise } from "../lib/motion.js";

  // Points, prizes and resets by hand
  let { shown = true } = $props();

  const MOST = 100;
  const t = $derived(app.t);
  const tag = $derived(t.date_locale);
  const boards = $derived(boardsOf(app.config, t));
  let chosen = $state(boardsOf(app.config)[0].id);
  const board = $derived(boards.some((one) => one.id === chosen) ? chosen : boards[0].id);
  let query = $state("");
  // A line of the board, or "player" for a citizen by the id of the player
  let picked = $state(null);
  let data = $state.raw(null);
  let turn = 0;

  const may = (right) => !app.viewOnly && office(app.config, app.council, right);
  const gives = $derived(may("prize") && hasPrizes(app.config, board));
  const label = $derived(boards.find((one) => one.id === board).label);
  const gangs = $derived(app.board ? [...app.board.rows.values()] : []);
  const rows = $derived(data ? holdersOf(data.board, gangs, data.month, data.ever).filter((row) => matches(query, row.name, row.tag)) : []);
  const holder = $derived(rows.find((row) => row.id === picked) || null);
  const byId = $derived(picked === "player" && data?.board === PEOPLE);

  onMount(() => app.readBoard());

  $effect(() => {
    app.rankTurn;
    const wanted = board;
    if (!shown) return;
    const mine = ++turn;
    read(wanted).then((answer) => {
      if (mine === turn && answer) data = answer;
    });
  });

  async function read(wanted) {
    const ever = await app.look("ranking", wanted, 0, null);
    const month = ever && (await app.look("ranking", wanted, ever.month, null));
    return month && { board: wanted, month, ever };
  }

  function pick(id) {
    if (id === picked) return;
    app.sound();
    picked = id;
  }

  function go(id) {
    app.sound();
    chosen = id;
    picked = null;
  }

  const ask = (kind) => app.ask({ kind, board, label, month: data.month.month, holder: byId ? null : holder });
</script>

{#snippet buttons()}
  {#if may("points")}<button type="button" class="btn main-one" onclick={() => ask("rank_points")}>{t.rank_give}</button>{/if}
  {#if gives}<button type="button" class="btn" onclick={() => ask("rank_reward")}><Icon name="gift" />{t.rank_reward}</button>{/if}
{/snippet}

<div class="bar">
  <Tabs items={boards} value={board} onchange={go} />
  <div class="right">
    <Search bind:value={query} hint={board === PEOPLE ? t.search_people : t.search_board} />
    {#if gives}<button type="button" class="btn" onclick={() => app.ask({ kind: "rank_prizes", board, label })}>{t.rank_prizes_edit}</button>{/if}
    {#if may("reset") && data}<button type="button" class="btn bad" onclick={() => app.ask({ kind: "rank_reset", board, label, month: data.month.month })}>{t.rank_reset}</button>{/if}
  </div>
</div>
<div class="split">
  <div class="list">
    <div class="head"><span></span><span></span><span>{data ? app.dates.month(data.month.month) : ""}</span><span>{t.rank_ever}</span></div>
    <div class="stack">
      {#key data?.board}
        <div class="scroll" transition:fade>
          {#if data?.board === PEOPLE && (may("points") || gives)}
            <button type="button" class="holder" class:chosen={picked === "player"} onclick={() => pick("player")}><span class="plus"><Icon name="plus" /></span><strong>{t.rank_give_id}</strong></button>
          {/if}
          {#each rows.slice(0, MOST) as row (row.id)}
            <button type="button" class="holder" class:chosen={row.id === picked} style="--tone:{toneOf(faceOf(app.config, row).color)}" onclick={() => pick(row.id)}>
              <Badge gang={faceOf(app.config, row)} size={38} />
              <strong class="cut">{row.name}</strong>
              <b class:none={!row.month}>{row.month === null ? "" : amountOf(row.month, tag)}</b>
              <span class="muted">{row.ever === null ? "" : amountOf(row.ever, tag)}</span>
            </button>
          {:else}
            {#if data?.board !== PEOPLE}<p class="empty">{data ? t.board_empty : ""}</p>{/if}
          {/each}
        </div>
      {/key}
    </div>
  </div>
  <aside class="pane" style="--tone:{holder ? toneOf(faceOf(app.config, holder).color) : ''}">
    {#if holder}
      {#key holder.id}
        <div class="one" in:rise={{ y: 0 }}>
          <Badge gang={faceOf(app.config, holder)} size={104} lift />
          <h2>{holder.name}</h2>
          <div class="facts">
            <div><span>{app.dates.month(data.month.month)}</span><span>{holder.month === null ? "" : fill(t.rank_points, { points: amountOf(holder.month, tag) })}</span></div>
            <div><span>{t.rank_ever}</span><span>{holder.ever === null ? "" : fill(t.rank_points, { points: amountOf(holder.ever, tag) })}</span></div>
          </div>
          <div class="acts-one">
            {@render buttons()}
            {#if may("reset") && (holder.month || holder.ever)}<button type="button" class="btn bad" onclick={() => ask("rank_reset")}>{t.rank_reset}</button>{/if}
          </div>
        </div>
      {/key}
    {:else if byId}
      <div class="one" in:rise={{ y: 0 }}>
        <h2>{t.rank_give_id}</h2>
        <p class="muted">{t.rank_give_id_text}</p>
        <div class="acts-one">{@render buttons()}</div>
      </div>
    {:else}
      <p class="alone muted">{t.rank_pick}</p>
    {/if}
  </aside>
</div>

<style>
  .list {
    display: flex;
    flex: 1;
    flex-direction: column;
    min-width: 0;
  }

  .stack {
    display: grid;
    flex: 1;
    grid-template-rows: minmax(0, 1fr);
    min-height: 0;
  }

  .stack > .scroll {
    grid-area: 1 / 1;
  }

  .head,
  .holder {
    display: grid;
    grid-template-columns: 3.8rem minmax(0, 1fr) 16rem 12rem;
    align-items: center;
    gap: 1.4rem;
    width: 100%;
    padding: 0 1.4rem;
    text-align: left;
  }

  .head {
    height: 3.4rem;
    color: var(--muted);
    font-size: 1.45rem;
  }

  .head span,
  .holder b,
  .holder .muted {
    text-align: right;
  }

  .holder {
    height: 5rem;
    border-radius: 1.3rem;
    transition: background-color var(--fast) var(--ease);
    margin-bottom: 0.4rem;
    background: rgba(255, 255, 255, 0.03);
  }

  .holder:hover {
    background: rgba(255, 255, 255, 0.07);
  }

  .holder.chosen {
    background: rgba(var(--tone), 0.3);
    box-shadow: inset 0 0 0 0.15rem rgba(var(--tone), 0.95), 0 0 0 0.3rem rgba(150, 170, 200, 0.12);
  }

  .holder strong {
    font-weight: 500;
  }

  .holder b {
    font: 600 1.6rem var(--font-ui);
  }

  .holder .none {
    color: var(--muted);
    font-weight: 400;
  }

  .plus {
    display: grid;
    place-items: center;
    width: 3.8rem;
    height: 3.8rem;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.075);
  }

  .one {
    display: flex;
    flex: 1;
    flex-direction: column;
    min-height: 0;
  }

  .one > :global(.badge) {
    margin: 0.8rem auto 1.4rem;
  }

  .one h2 {
    text-align: center;
  }

  .one p {
    margin-top: 0.8rem;
    text-align: center;
  }

  .acts-one {
    display: grid;
    gap: 0.9rem;
    margin-top: auto;
  }
</style>
