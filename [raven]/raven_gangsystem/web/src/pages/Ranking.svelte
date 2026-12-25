<script>
  import { untrack } from "svelte";
  import Icon from "../components/Icon.svelte";
  import Prizes from "../components/Prizes.svelte";
  import RankLog from "../components/RankLog.svelte";
  import Rewards from "../components/Rewards.svelte";
  import Standings from "../components/Standings.svelte";
  import Stay from "../components/Stay.svelte";
  import Tabs from "../components/Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { PEOPLE, boardsOf, fill, hasPrizes, monthBeside } from "../lib/logic.js";

  let { shown = true } = $props();

  const t = $derived(app.t);
  const ranking = $derived(app.config.ranking);
  const boards = $derived(boardsOf(app.config, t));
  let chosen = $state(app.own?.gang.type || PEOPLE);
  const board = $derived(boards.some((one) => one.id === chosen) ? chosen : boards[0].id);
  let ever = $state(!app.config.ranking.monthly);
  // Empty is the one that runs
  let month = $state(null);
  let group = $state("all");
  let side = $state("log");

  let page = $state.raw(null);
  let won = $state.raw([]);
  let turn = 0;
  let wonTurn = 0;

  const groups = $derived([{ id: "all", label: t.rank_all }, ...ranking.groups.map((one) => ({ id: one.name, label: one.label }))]);
  const at = $derived(month ?? page?.month);
  const before = $derived(page && monthBeside(page, at, -1));
  const after = $derived(page && monthBeside(page, at, 1));
  const prizes = $derived(hasPrizes(app.config, board));
  const takes = $derived(!!app.config.features.prizes && !app.away.rewards);
  const sides = $derived([
    ...(app.config.features.rankLog ? [{ id: "log", label: t.rank_log }] : []),
    ...(prizes ? [{ id: "prizes", label: t.rank_prizes }, { id: "rewards", label: won.length > 0 ? `${t.rank_rewards} (${won.length})` : t.rank_rewards }] : []),
  ]);
  const open = $derived(sides.some((one) => one.id === side) ? side : sides[0]?.id);

  $effect(() => {
    app.rankTurn;
    app.own?.gang.id;
    // A server that counts on for ever starts with that, so the month has to be named there
    const span = ever ? 0 : month ?? (ranking.monthly ? null : untrack(() => page?.month ?? null));
    const wanted = [board, span, group === "all" ? null : group];
    if (!shown) return;
    const mine = ++turn;
    app.look("ranking", ...wanted).then((answer) => {
      if (mine === turn && answer) page = { ...answer, key: wanted.join(":") };
    });
  });

  $effect(() => {
    app.rankTurn;
    app.own?.gang.id;
    if (!takes) won = [];
    if (!shown || !takes) return;
    const mine = ++wonTurn;
    app.look("won").then((answer) => {
      if (mine === wonTurn && answer) won = answer.rows;
    });
  });

  function set(change) {
    app.sound();
    change();
  }
</script>

<section class="main">
  <div class="bar">
    <Tabs items={boards} value={board} onchange={(id) => set(() => (chosen = id))} look="plain" />
    <div class="right">
      <div class="months" class:gone={ever}>
        <button type="button" class="btn square" aria-label={t.rank_before} disabled={ever || !before} onclick={() => set(() => (month = before))}><Icon name="prev" /></button>
        <span>{app.dates.month(at)}</span>
        <button type="button" class="btn square" aria-label={t.rank_after} disabled={ever || !after} onclick={() => set(() => (month = after === page.month ? null : after))}><Icon name="next" /></button>
      </div>
      <Tabs items={[{ id: "month", label: t.rank_month }, { id: "ever", label: t.rank_ever }]} value={ever ? "ever" : "month"} onchange={(id) => set(() => (ever = id === "ever"))} />
    </div>
  </div>
  <div class="split">
    <div class="left">
      {#if ranking.groups.length > 1}
        <div class="groups">
          <div class="scroll-x"><Tabs items={groups} value={group} onchange={(id) => set(() => (group = id))} /></div>
          <span class="muted till" class:gone={ever || !!month || !page}>{page ? fill(t.rank_till, { date: app.dates.day(page.till - 1) }) : ""}</span>
        </div>
      {/if}
      <div class="stand">
        {#key page?.key}<Standings {page} />{/key}
      </div>
    </div>
    {#if sides.length > 0}
      <aside class="pane">
        {#if sides.length > 1}<Tabs items={sides} value={open} onchange={(id) => set(() => (side = id))} wide />{:else}<h2>{sides[0].label}</h2>{/if}
        <Stay ids={sides.map((one) => one.id)} at={open}>
          {#snippet page(id, up)}
            {#if id === "log"}
              <RankLog {board} shown={shown && up} />
            {:else if id === "prizes"}
              <Prizes {board} shown={shown && up} />
            {:else}
              <Rewards {board} {won} shown={shown && up} />
            {/if}
          {/snippet}
        </Stay>
      </aside>
    {/if}
  </div>
</section>

<style>
  .months {
    display: grid;
    grid-template-columns: auto 17rem auto;
    align-items: center;
    font: 600 1.6rem var(--font-ui);
    text-align: center;
  }

  .months,
  .till {
    transition: opacity var(--fast) var(--ease);
  }

  .gone {
    opacity: 0;
  }

  .left {
    display: flex;
    flex: 1;
    flex-direction: column;
    min-width: 0;
    gap: 1.4rem;
  }

  .groups {
    display: flex;
    flex: none;
    align-items: center;
    justify-content: space-between;
    gap: 1.6rem;
  }

  .scroll-x {
    min-width: 0;
    overflow-x: auto;
    border-radius: 0.7rem;
  }

  .scroll-x :global(.tabs) {
    width: max-content;
  }

  .till {
    flex: none;
    font-size: 1.5rem;
  }

  .stand {
    display: grid;
    flex: 1;
    grid-template-rows: minmax(0, 1fr);
    min-height: 0;
  }

  .pane {
    width: 44rem;
    padding: 1.4rem 1.6rem 0;
  }

  .pane > :global(.tabs) {
    flex: none;
    margin-bottom: 0.8rem;
  }
</style>
