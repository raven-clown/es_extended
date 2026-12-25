<script>
  import { app } from "../lib/store.svelte.js";
  import { joined, rankText } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // Who got how many points on a board, why and when
  let { board, shown = true } = $props();

  const t = $derived(app.t);
  let list = $state.raw(null);
  let turn = 0;

  async function read(before) {
    const mine = ++turn;
    const page = await app.look("rank_log", board, before);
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
</script>

<div class="stack">
  {#key list?.board}
    <div class="scroll" transition:fade>
      {#each list?.rows || [] as row (row.id)}
        {@const line = rankText(app.config, row, t, app.dates)}
        <div class="entry" in:fade>
          <span class="amount" class:less={row.points < 0}>{line.amount || ""}</span>
          <span class="what">
            <strong class="wrap">{line.title}</strong>
            {#if row.reason}<span class="wrap">{row.reason}</span>{/if}
            <small class="wrap">{line.small}</small>
          </span>
          <small class="end">{app.dates.day(row.at)}<br />{app.dates.time(row.at)}</small>
        </div>
      {:else}
        <p class="empty">{list ? t.rank_log_empty : ""}</p>
      {/each}
      {#if list?.more}<button type="button" class="btn slim" onclick={() => read(list.more)}>{t.more}</button>{/if}
    </div>
  {/key}
</div>

<style>
  .stack {
    display: grid;
    flex: 1;
    grid-template-rows: minmax(0, 1fr);
    min-height: 0;
  }

  .scroll {
    grid-area: 1 / 1;
    padding-bottom: 1.6rem;
  }

  .entry {
    display: grid;
    grid-template-columns: 6.6rem minmax(0, 1fr) auto;
    gap: 1.2rem;
    padding: 1.1rem 0;
  }

  .entry + .entry {
    border-top: 1px solid var(--line);
  }

  .amount {
    color: rgb(var(--ok-rgb));
    font: 600 1.65rem/1.55 var(--font-ui);
  }

  .less {
    color: var(--red-text);
  }

  .what > * {
    display: block;
  }

  strong {
    font-weight: 500;
  }

  .what > span {
    color: var(--text-2);
    font-size: 1.5rem;
  }

  small {
    color: var(--muted);
    font-size: 1.4rem;
    line-height: 1.6;
  }

  .btn {
    display: flex;
    margin: 1rem auto 0;
  }
</style>
