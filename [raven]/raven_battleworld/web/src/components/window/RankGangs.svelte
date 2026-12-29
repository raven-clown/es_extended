<script>
  import { flip } from "svelte/animate";
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import { book, rank } from "../../lib/books.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { pair } from "../../lib/shade.js";
  import { part } from "../../lib/stats.js";
  import { fill, num } from "../../lib/text.js";

  let { L } = $props();

  const rows = $derived((book.gangs?.rows ?? []).map((row, i) => ({ ...row, place: i + 1, side: book.gangs.gangs[row.gang] ?? { name: "?" } })));
  // The first one stands in the middle
  const podium = $derived([rows[1], rows[0], rows[2]].filter(Boolean));
  const tone = (side) => pair(side.color, null, app.config.colors)[0];
  const moves = { duration: reduced() ? 0 : 250, easing: glideOut };
</script>

{#if rows.length > 0}
  <div class="all" use:more in:dissolve={{ duration: 200 }}>
    <div class="podium">
      {#each podium as row (row.gang)}
        <div class="card p{row.place}" style="--tone:{tone(row.side).raw.join(',')}" in:dissolve={{ duration: 200 }}>
          <Badge side={row.side} size={row.place === 1 ? 108 : 92} />
          <div><small>{fill(L.rank_of, row.place)}</small><b>{row.side.name}</b><span>{fill(L.won_lost, row.wins, row.losses)}</span></div>
          <strong>{num(row.points)}</strong>
        </div>
      {/each}
    </div>
    {#each rows.slice(3) as row (row.gang)}
      <div class="row" animate:flip={moves} in:dissolve={{ duration: 200 }}>
        <i>{row.place}</i><Badge side={row.side} size={40} /><b>{row.side.name}</b><span>{fill(L.won_lost, row.wins, row.losses)}</span><span>{fill(L.win_share, part(row.wins, row.matches))}</span><strong>{num(row.points)}</strong>
      </div>
    {/each}
  </div>
{:else}
  <Empty waits={!book.gangs && !book.failed.gangs} failed={book.failed.gangs} rows={7} height={64} gap={6} text={L.no_ranking} hint={L.no_ranking_hint} {L} onagain={() => rank()} />
{/if}

<style>
  .all {
    height: 100%;
    overflow-y: auto;
  }
  .podium {
    display: grid;
    grid-template-columns: minmax(0, 442fr) minmax(0, 508fr) minmax(0, 442fr);
    align-items: end;
    gap: calc(12 * var(--u));
    height: calc(222 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  .card {
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    height: calc(190 * var(--u));
    padding: 0 calc(26 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(90% 150% at 8% 40%, rgba(var(--tone), 0.62), rgba(var(--tone), 0.12) 82%), rgba(3, 5, 9, 0.42);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--tone), 0.5), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.2);
  }
  .p1 {
    grid-area: 1 / 2;
    height: calc(222 * var(--u));
  }
  .p2 {
    grid-area: 1 / 1;
  }
  .p3 {
    grid-area: 1 / 3;
    height: calc(166 * var(--u));
  }
  .card div {
    flex: 1;
    min-width: 0;
  }
  small,
  .card span,
  .row span {
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .card b {
    display: block;
    font: 600 calc(26 * var(--u)) / 1.4 var(--font-head);
  }
  .p1 b {
    font-size: calc(31 * var(--u));
  }
  b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .card strong {
    font: 600 calc(38 * var(--u)) / 1.2 var(--font-head);
  }
  .p1 strong {
    font-size: calc(48 * var(--u));
  }
  .row {
    display: grid;
    grid-template-columns: calc(32 * var(--u)) calc(40 * var(--u)) minmax(0, 1fr) calc(220 * var(--u)) calc(190 * var(--u)) calc(90 * var(--u));
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(64 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(22 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  i {
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    color: var(--muted);
  }
  .row b {
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
  }
  .row strong {
    text-align: right;
    font: 600 calc(22 * var(--u)) / 1.4 var(--font-head);
  }
</style>
