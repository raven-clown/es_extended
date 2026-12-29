<script>
  import Thing from "./Thing.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, handText, joined, thingText } from "../lib/logic.js";
  import { fade, shuffle } from "../lib/motion.js";

  // What waits for this player, and everything a board won
  let { board, won, shown = true } = $props();

  const t = $derived(app.t);
  let list = $state.raw(null);
  let turn = 0;

  async function read(before) {
    const mine = ++turn;
    const page = await app.look("rewards", board, before);
    if (mine !== turn || !page) return;
    const same = list?.board === board;
    const next = before && same ? { rows: [...list.rows, ...page.rows], more: page.more } : same ? joined(list, page) : page;
    list = { board, ...next };
  }

  $effect(() => {
    app.rankTurn;
    board;
    if (shown) read(null);
  });

  async function take(row) {
    await app.act("reward_take", row.gang || null, row.id);
    // Also when somebody else was first
    app.rankTurn++;
  }

  const why = (row) => (row.place ? fill(t.rank_rewards_place, { place: row.place, month: app.dates.month(row.month) }) : row.why || row.reason || t.rank_rewards_extra);

  function stands(row) {
    if (row.taken) return fill(t.rank_rewards_taken, { name: row.taker || "", date: app.dates.day(row.taken) });
    return row.over ? t.rank_rewards_over : t.rank_rewards_open;
  }
</script>

<div class="scroll all">
  {#if won.length > 0}
    <div class="label">{t.rank_won}</div>
    {#each won as row (row.id)}
      <div class="mine" animate:shuffle in:fade>
        <Thing good={row.thing} />
        <span class="cut">
          <strong class="cut">{thingText(row.thing, t.date_locale)}</strong>
          <small class="cut" title={why(row)}>{why(row)}</small>
          {#if row.till || row.tag}<small class="cut">{[row.tag && fill(t.rank_won_gang, { gang: row.tag }), row.till && fill(t.rank_won_till, { date: app.dates.day(row.till) })].filter(Boolean).join(", ")}</small>{/if}
        </span>
        {#if row.may && !app.viewOnly}<button type="button" class="btn slim main-one" disabled={app.busy} onclick={() => take(row)}>{t.rank_take}</button>{/if}
      </div>
    {/each}
  {/if}
  <div class="stack">
    {#key list?.board}
      <div transition:fade>
        {#each list?.rows || [] as row (row.id)}
          <div class="entry" in:fade>
            <Thing good={row.thing} />
            <span class="what">
              <strong class="wrap">{row.holder.name}</strong>
              <span class="wrap">{thingText(row.thing, t.date_locale)}</span>
              <small class="wrap">{why(row)}{row.place ? "" : `, ${handText(row, t)}`}</small>
              <small class="wrap">{stands(row)}</small>
            </span>
            <small class="end">{app.dates.day(row.at)}</small>
          </div>
        {:else}
          <p class="empty">{list ? t.rank_rewards_empty : ""}</p>
        {/each}
        {#if list?.more}<button type="button" class="btn slim more" onclick={() => read(list.more)}>{t.more}</button>{/if}
      </div>
    {/key}
  </div>
</div>

<style>
  .all {
    padding: 0.8rem 0 1.6rem;
  }

  .stack {
    display: grid;
  }

  .stack > div {
    grid-area: 1 / 1;
    min-width: 0;
  }

  .mine {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.3rem;
    margin-bottom: 0.8rem;
    padding: 1.1rem 1.2rem;
    border-radius: 1.5rem;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.4), rgba(var(--accent-rgb), 0.12));
    box-shadow: inset 0 0 0 0.15rem rgba(var(--accent-rgb), 0.8);
  }

  .mine small {
    color: var(--text);
  }

  .entry {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    gap: 1.3rem;
    padding: 1.2rem 0;
  }

  .entry + .entry {
    border-top: 1px solid var(--line);
  }

  .what > * {
    display: block;
  }

  strong {
    display: block;
    font-weight: 500;
  }

  .what > span {
    color: var(--text-2);
    font-size: 1.5rem;
  }

  small {
    display: block;
    color: var(--muted);
    font-size: 1.4rem;
    line-height: 1.6;
  }

  .more {
    display: flex;
    margin: 1rem auto 0;
  }
</style>
