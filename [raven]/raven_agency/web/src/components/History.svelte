<script>
  import { untrack } from "svelte";
  import Segmented from "./Segmented.svelte";
  import { ask, read, win } from "../lib/agency.svelte.js";
  import { ahead, list as listOf, rankName } from "../lib/board.js";
  import { happened, when } from "../lib/format.js";
  import { dissolve, glide } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  let { config, shown } = $props();

  // The place of each is its number on the server
  const FILTERS = ["all", "people", "duty", "pay"];
  const MOVE = 60;

  const L = $derived(config.locale);
  const board = $derived(read.board);
  let filter = $state("all");
  let rows = $state.raw([]);
  let further = $state(false);
  // "" until the first answer is here
  let state = $state("");
  let list;
  let turn = 0;
  let loading = false;

  const filters = $derived(FILTERS.filter((name) => name !== "pay" || (config.pay && board.setup?.pay)));

  const what = () => ({ filter: FILTERS.indexOf(filter) + 1 });

  // What is there stays until the new rows come
  async function load() {
    const mine = (turn += 1);
    loading = false;
    const answer = await ask("log", what());
    if (mine !== turn) return;
    if (answer) rows = listOf(answer.rows);
    else if (state !== "here") rows = [];
    further = answer?.more === true;
    state = answer ? "here" : "failed";
    list?.scrollTo(0, 0);
  }

  async function older() {
    const last = rows.at(-1);
    if (!further || loading || !last || list.scrollHeight - list.clientHeight - list.scrollTop > 600) return;
    const mine = turn;
    loading = true;
    const answer = await ask("log", { ...what(), before: last.id });
    if (mine !== turn) return;
    loading = false;
    if (!answer) return;
    rows = [...rows, ...listOf(answer.rows)];
    further = answer.more === true;
  }

  $effect(() => {
    void [filter, win.turn];
    if (shown) untrack(load);
  });

  $effect(() => {
    const { lines } = read;
    if (shown && state === "here") untrack(() => (rows = ahead(rows, lines, filter)));
  });
</script>

<div class="table" style="--cols:calc(200 * var(--u)) calc(270 * var(--u)) 1fr">
  <div class="tools"><Segmented items={filters.map((name) => ({ name, label: L[`show_${name}`] }))} value={filter} onchange={(name) => (filter = name)} /></div>
  <div class="names"><span>{L.col_time}</span><span>{L.col_who}</span><span>{L.col_what}</span></div>
  <div class="lines" bind:this={list} onscroll={older} use:more>
    {#if state}
      {#each rows as line (line.id)}
        {@const text = happened(line, (grade) => rankName(board, grade), L, config.currency)}
        <div class="line" in:dissolve animate:glide={{ on: rows.length <= MOVE }}>
          <span class="time">{when(line.at, win.now, L)}</span><b>{text.who}</b><span>{text.what}{#if text.reason}<em>{text.reason}</em>{/if}</span>
        </div>
      {:else}
        <p class="none" in:dissolve>{state === "failed" ? L.failed : L.no_history}</p>
      {/each}
    {:else if shown}
      <div class="ghosts">{#each { length: 9 } as _, i (i)}<i></i>{/each}</div>
    {/if}
  </div>
</div>

<style>
  .table {
    height: 100%;
    display: flex;
    flex-direction: column;
  }
  .tools {
    flex: none;
  }
  .line {
    height: calc(56 * var(--u));
  }
  .time {
    color: var(--muted);
  }
  em {
    margin-left: calc(14 * var(--u));
    font-style: normal;
    color: var(--muted);
  }
  p {
    margin: 0;
  }
</style>
