<script>
  import Badge from "../Badge.svelte";
  import Detail from "./Detail.svelte";
  import Empty from "./Empty.svelte";
  import Segmented from "../Segmented.svelte";
  import { arenaOf, book, further, past, show } from "../../lib/books.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { SCOPE, part, when, wonBy } from "../../lib/stats.js";
  import { fill, num } from "../../lib/text.js";

  let { L, onperson } = $props();

  let typing = 0;
  const data = $derived(book.history);
  const scope = $derived(data?.scope ?? book.scope);
  const own = $derived(scope !== SCOPE.all);

  // Whose match it is: the side of the person, or the side of a gang they are in
  const sideOf = (row) => (scope === SCOPE.own ? row.side : scope === SCOPE.gang ? (book.mine.includes(row.a.id) ? 1 : 2) : 0);

  function search() {
    clearTimeout(typing);
    typing = setTimeout(() => past(), 300);
  }

  function near(e) {
    const node = e.currentTarget;
    if (node.scrollHeight - node.clientHeight - node.scrollTop < node.clientHeight * 0.6) further();
  }
</script>

<div class="history">
  <div class="side">
    <Segmented width={152} items={[{ name: SCOPE.all, label: L.scope_all }, ...(book.mine.length > 0 ? [{ name: SCOPE.gang, label: L.scope_gang }] : []), { name: SCOPE.own, label: L.scope_own }]} value={book.scope} onchange={(value) => past({ scope: value })} />
    <input class="field" bind:value={book.text} placeholder={L.history_search} maxlength="40" oninput={search} />
    <div class="sum">
      {#if data}{#if own}<span>{fill(L.won_lost, num(data.wins), num(data.losses))}</span><b>{fill(L.win_share, part(data.wins, data.matches))}</b>{:else}<span>{fill(L.all_matches, num(data.matches))}</span>{/if}{/if}
    </div>
    <div class="list">
      {#if data?.rows.length > 0}
        <div class="scroll" use:more onscroll={near} in:dissolve={{ duration: 200 }}>
          {#each data.rows as row (row.code)}
            {@const side = sideOf(row)}
            {@const won = side ? wonBy(row, side) : 0}
            <button type="button" class="row" class:on={row.code === book.code} in:dissolve={{ duration: 200 }} onclick={() => show(row.code)}>
              {#if side}
                {@const other = side === 1 ? row.b : row.a}
                <Badge side={other} size={42} />
                <span class="name"><b>{other.name}</b><small>{when(row.ended, L)}, {arenaOf(row.arena)}</small></span>
                <span class="score"><strong>{side === 1 ? row.scoreA : row.scoreB} : {side === 1 ? row.scoreB : row.scoreA}</strong><small class:won={won === 1}>{[L.draw_word, L.won_word, L.lost_word][won]}</small></span>
              {:else}
                <span class="both"><Badge side={row.a} size={36} /><Badge side={row.b} size={36} /></span>
                <span class="name"><b>{row.a.name} {L.vs} {row.b.name}</b><small>{when(row.ended, L)}, {arenaOf(row.arena)}</small></span>
                <span class="score"><strong>{row.scoreA} : {row.scoreB}</strong><small>{row.code}</small></span>
              {/if}
            </button>
          {/each}
        </div>
      {:else}
        <Empty waits={!data && !book.failed.history} failed={book.failed.history} height={72} gap={6} rows={7} text={L.history_none} hint={book.text ? L.history_none_search : L.history_none_hint} {L} onagain={() => past()} />
      {/if}
    </div>
  </div>
  <Detail {L} {onperson} />
</div>

<style>
  .history {
    position: absolute;
    inset: calc(20 * var(--u)) calc(22 * var(--u)) calc(22 * var(--u));
    display: grid;
    grid-template-columns: calc(470 * var(--u)) minmax(0, 1fr);
    gap: calc(22 * var(--u));
  }
  .side {
    display: flex;
    flex-direction: column;
    min-height: 0;
  }
  .field {
    flex: none;
    margin-top: calc(12 * var(--u));
  }
  .sum {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(50 * var(--u));
    padding: 0 calc(6 * var(--u));
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .sum b {
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .scroll {
    height: 100%;
    overflow-y: auto;
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    width: 100%;
    height: calc(72 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(16 * var(--u));
    border: 0;
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .row:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.24);
  }
  .row.on {
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .both {
    flex: none;
    display: flex;
    gap: calc(4 * var(--u));
  }
  .name {
    flex: 1;
    min-width: 0;
  }
  b,
  small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .name b {
    font: 600 calc(17 * var(--u)) / 1.45 var(--font-head);
  }
  small {
    font: 400 calc(14.5 * var(--u)) / 1.45 var(--font-body);
    color: var(--muted);
  }
  .score {
    flex: none;
    text-align: right;
  }
  strong {
    display: block;
    font: 600 calc(21 * var(--u)) / 1.35 var(--font-head);
  }
  .row.on small {
    color: var(--text);
  }
  .won {
    color: var(--ok);
  }
</style>
