<script>
  import { flip } from "svelte/animate";
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import { book, nameOf, rank } from "../../lib/books.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { SORTS, kdaOf, nobody, part } from "../../lib/stats.js";
  import { fill, num } from "../../lib/text.js";

  let { L, onperson } = $props();

  // The heads change together with the rows they belong to
  const sort = $derived(book.players?.sort ?? book.sort);
  const own = $derived(!SORTS.includes(sort));
  const last = $derived(own ? (book.extra.find(([name]) => name === sort)?.[1] ?? "") : L.col_points);
  const rows = $derived((book.players?.rows ?? []).map((row, i) => ({ ...row, place: i + 1, side: book.players.gangs[row.gang] })));
  const opens = $derived(Boolean(app.config.features.stats));
  const moves = { duration: reduced() ? 0 : 250, easing: glideOut };
</script>

<div class="table">
  <div class="line heads">
    <span></span><span></span><span class="left">{L.table_name}</span><span>{L.col_matches}</span><span>{L.col_won}</span><span>{L.table_kills}</span><span>{L.table_deaths}</span><span>{L.table_assists}</span><span>{L.kda}</span><span>{L.col_main}</span><span>{L.table_revives}</span><span>{L.col_mvp}</span><span>{last}</span>
  </div>
  <div class="rows">
    {#if rows.length > 0}
      <div class="scroll" use:more in:dissolve={{ duration: 200 }}>
        {#each rows as row (row.number)}
          <button type="button" class="line" class:me={row.number === book.me} disabled={!opens || (!book.others && row.number !== book.me)} animate:flip={moves} in:dissolve={{ duration: 200 }} onclick={() => onperson({ number: row.number, name: row.name, gang: row.side })}>
            <i>{row.place}</i><Badge side={row.side ?? nobody(L)} size={42} /><b class="left">{row.name}</b>
            <span>{num(row.matches)}</span><span class:big={sort === "rate"}>{part(row.wins, row.matches)}%</span><span class:big={sort === "kills"}>{num(row.kills)}</span><span>{num(row.deaths)}</span><span>{num(row.assists)}</span><span class:big={sort === "kda"}>{kdaOf(row)}</span>
            <span class="weapon">{row.weapon === undefined ? "" : nameOf(row.weapon)}</span><span class:big={sort === "revives"}>{num(row.revives)}</span><span class:big={sort === "mvps"}>{num(row.mvps)}</span>
            <span class:big={sort === "points" || own}>{#if own}{num(row.value)}{:else}{num(row.points + (row.more ?? 0))}{#if row.more}<small title={L.other_scripts}>{row.more > 0 ? "+" : ""}{num(row.more)}</small>{/if}{/if}</span>
          </button>
        {/each}
      </div>
    {:else}
      <Empty waits={!book.players && !book.failed.players} failed={book.failed.players} text={L.no_ranking} hint={fill(L.least_matches, book.players?.least ?? 1)} {L} onagain={() => rank()} />
    {/if}
  </div>
</div>

<style>
  .table {
    display: flex;
    flex-direction: column;
    height: 100%;
  }
  .rows {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .scroll {
    height: 100%;
    overflow-y: auto;
  }
  .line {
    display: grid;
    grid-template-columns: calc(34 * var(--u)) calc(42 * var(--u)) minmax(0, 1fr) repeat(5, calc(74 * var(--u))) calc(88 * var(--u)) calc(156 * var(--u)) calc(76 * var(--u)) calc(66 * var(--u)) calc(118 * var(--u));
    align-items: center;
    gap: calc(14 * var(--u));
    width: 100%;
    height: calc(60 * var(--u));
    padding: 0 calc(20 * var(--u));
    border: 0;
    background: rgba(255, 255, 255, 0.03);
    color: var(--text);
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    text-align: right;
    transition: background-color var(--dur-fast) var(--ease);
    border-radius: calc(14 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  button.line:not(:disabled) {
    cursor: pointer;
  }
  button.line:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.07);
  }
  .heads {
    flex: none;
    height: calc(38 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
    background: none;
  }
  .heads span {
    white-space: nowrap;
  }
  .heads span:last-child {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .left {
    text-align: left;
  }
  i {
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    text-align: left;
    color: var(--muted);
  }
  b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
  }
  .weapon {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .big {
    font: 600 calc(21 * var(--u)) / 1.4 var(--font-head);
    color: #fff;
  }
  small {
    margin-left: calc(6 * var(--u));
    font: 400 calc(14 * var(--u)) / 1 var(--font-body);
    color: var(--muted);
  }
  .me {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
</style>
