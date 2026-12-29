<script>
  import Arm from "../Arm.svelte";
  import Badge from "../Badge.svelte";
  import { arenaOf, nameOf } from "../../lib/books.svelte.js";
  import { more } from "../../lib/scroll.js";
  import { kdaOf, when } from "../../lib/stats.js";
  import { num } from "../../lib/text.js";

  // The last matches of a person, small next to their weapons or wide on their own page
  let { data, L, wide = false, onmatch } = $props();
</script>

<div class="lately" class:wide>
{#if wide}<div class="line heads"><span></span><span class="name">{L.against}</span><span>{L.table_weapons}</span><span>{L.table_kills} / {L.table_deaths} / {L.table_assists}</span><span>{L.kda}</span><span>{L.table_damage}</span><em></em><span>{L.result}</span></div>{/if}
<div class="scroll" use:more>
  {#each data.line as row (row.code)}
    <button type="button" class="line" disabled={!onmatch} onclick={() => onmatch(row.code)}>
      <Badge side={row.other} size={36} />
      <span class="name"><b>{row.other.name}</b><small>{when(row.ended, L)}{wide ? `, ${arenaOf(row.arena)}, ${row.code}` : ""}</small></span>
      <span class="arms">{#each row.arms.slice(0, wide ? 3 : 2) as [code, kills], i (i)}<span title={nameOf(code)}><Arm {code} width={40} height={18} />{kills}</span>{/each}</span>
      {#if wide}<span>{row.kills} / {row.deaths} / {row.assists}</span><span>{kdaOf(row)}</span><span>{num(row.damage)}</span><em>{row.mvp ? L.col_mvp : ""}</em>{:else}<span>{row.kills} / {row.deaths}</span>{/if}
      <strong class:won={row.won === 1}>{row.scoreA} : {row.scoreB}</strong>
    </button>
  {:else}<p>{L.no_matches_yet}</p>{/each}
</div>
</div>

<style>
  .lately {
    flex: 1;
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
  }
  .scroll {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .line {
    display: grid;
    grid-template-columns: calc(36 * var(--u)) minmax(0, 1fr) auto calc(50 * var(--u)) calc(54 * var(--u));
    align-items: center;
    gap: calc(13 * var(--u));
    width: 100%;
    height: calc(72 * var(--u));
    padding: 0;
    border: 0;
    border-top: 1px solid var(--line);
    background: transparent;
    color: var(--text-2);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    text-align: right;
    white-space: nowrap;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .wide .line {
    grid-template-columns: calc(36 * var(--u)) minmax(0, 1fr) calc(216 * var(--u)) calc(176 * var(--u)) calc(56 * var(--u)) calc(66 * var(--u)) calc(44 * var(--u)) calc(60 * var(--u));
    padding: 0 calc(16 * var(--u));
  }
  .line.heads {
    flex: none;
    height: calc(38 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
  }
  button:not(:disabled) {
    cursor: pointer;
  }
  button:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.045);
    border-radius: calc(12 * var(--u));
  }
  .name {
    min-width: 0;
    text-align: left;
  }
  b,
  small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  b {
    font: 600 calc(16.5 * var(--u)) / 1.45 var(--font-head);
    color: var(--text);
  }
  small {
    font: 400 calc(14.5 * var(--u)) / 1.45 var(--font-body);
    color: var(--muted);
  }
  .arms,
  .arms span {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .arms {
    justify-content: flex-end;
    gap: calc(12 * var(--u));
    overflow: hidden;
  }
  strong {
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
  }
  .won {
    color: var(--ok);
  }
  em {
    font: 600 calc(14.5 * var(--u)) / 1.5 var(--font-head);
    color: #ffd76a;
  }
  p {
    margin: calc(120 * var(--u)) 0 0;
    text-align: center;
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
</style>
