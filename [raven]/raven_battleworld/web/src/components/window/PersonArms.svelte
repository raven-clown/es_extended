<script>
  import Arm from "../Arm.svelte";
  import Lately from "./Lately.svelte";
  import { nameOf } from "../../lib/books.svelte.js";
  import { more } from "../../lib/scroll.js";
  import { part, per } from "../../lib/stats.js";
  import { num } from "../../lib/text.js";

  let { data, L, onmatch } = $props();

  const all = $derived(data.sum[3]);
  const rows = $derived([...data.arms].sort((a, b) => b.kills - a.kills || b.damage - a.damage));
  const most = $derived(Math.max(1, ...rows.map((row) => row.kills)));
  // Only guns can hit a head
  const heads = $derived(rows.some((row) => row.heads > 0));
</script>

<div class="arms">
  <div class="list" class:heads>
    <div class="row top"><span></span><span class="left">{L.col_weapon}</span><span></span><span>{L.table_kills}</span><span>{L.col_share}</span><span>{L.col_per}</span><span>{L.table_damage}</span>{#if heads}<span>{L.col_heads}</span>{/if}<span>{L.col_by}</span></div>
    <div class="scroll" use:more>
      {#each rows as row (row.weapon)}
        <div class="row"><Arm code={row.weapon} width={56} height={26} /><b class="left">{nameOf(row.weapon)}</b><span class="line"><u style="transform:scaleX({row.kills / most})"></u></span><strong>{num(row.kills)}</strong><span>{part(row.kills, all)}%</span><span>{per(row.kills, row.rounds)}</span><span>{num(row.damage)}</span>{#if heads}<span>{part(row.heads, row.kills)}%</span>{/if}<span>{num(row.deaths)}</span></div>
      {:else}<p>{L.no_matches_yet}</p>{/each}
    </div>
  </div>
  <div class="lately"><h3>{L.lately_used}</h3><Lately {data} {L} {onmatch} /></div>
</div>

<style>
  .arms {
    display: grid;
    grid-template-columns: minmax(0, 908fr) minmax(0, 452fr);
    gap: calc(28 * var(--u));
    height: 100%;
    padding-top: calc(4 * var(--u));
  }
  .list,
  .lately {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
  }
  .lately {
    padding-left: calc(28 * var(--u));
    border-left: 1px solid var(--line-strong);
  }
  .scroll {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  h3 {
    flex: none;
    margin: 0;
    height: calc(38 * var(--u));
    font: 600 calc(16 * var(--u)) / calc(38 * var(--u)) var(--font-head);
    color: var(--text-2);
  }
  .row {
    display: grid;
    grid-template-columns: calc(56 * var(--u)) minmax(0, 1fr) calc(230 * var(--u)) calc(64 * var(--u)) calc(68 * var(--u)) calc(88 * var(--u)) calc(78 * var(--u)) calc(80 * var(--u));
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(18 * var(--u));
    border-top: 1px solid var(--line);
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    text-align: right;
  }
  .heads .row {
    grid-template-columns: calc(56 * var(--u)) minmax(0, 1fr) calc(150 * var(--u)) calc(64 * var(--u)) calc(68 * var(--u)) calc(88 * var(--u)) calc(78 * var(--u)) calc(78 * var(--u)) calc(80 * var(--u));
  }
  .top {
    flex: none;
    height: calc(38 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .top span {
    white-space: nowrap;
  }
  .left {
    text-align: left;
  }
  b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
  }
  strong {
    font: 600 calc(21 * var(--u)) / 1.4 var(--font-head);
  }
  .line {
    height: calc(8 * var(--u));
    overflow: hidden;
    border-radius: calc(3 * var(--u));
  }
  u {
    display: block;
    height: 100%;
    border-radius: calc(3 * var(--u));
    background: var(--accent);
    transform-origin: left;
    transition: transform 250ms var(--ease);
  }
  p {
    margin: calc(120 * var(--u)) 0 0;
    text-align: center;
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
</style>
