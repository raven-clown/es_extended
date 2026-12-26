<script>
  import Lately from "./Lately.svelte";
  import { more } from "../../lib/scroll.js";
  import { fill, num } from "../../lib/text.js";

  let { data, L, onmatch } = $props();

  const [streak, result] = $derived(data.streak);
  const last = $derived(data.line.slice(0, 10));
  const won = $derived(last.filter((row) => row.won === 1).length);
  const lost = $derived(last.filter((row) => row.won === 2).length);
  const rows = $derived([
    [L.streak, streak > 0 ? fill(result === 1 ? L.streak_won : L.streak_lost, streak) : L.nobody], [L.last_ten, fill(L.won_lost, won, lost)], [L.alone_won, num(data.sum[11])], [L.all_points, num(data.sum[13])],
    ...(data.added !== 0 ? [[L.other_scripts, `${data.added > 0 ? "+" : ""}${num(data.added)}`]] : []),
  ]);
</script>

<div class="past">
  <Lately {data} {L} {onmatch} wide />
  <div class="side" use:more>
    {#each rows as [label, value] (label)}<div><span>{label}</span><b>{value}</b></div>{/each}
    {#if data.more.length > 0}<h3>{L.other_numbers}</h3>{#each data.more as [label, value], i (i)}<div><span>{label}</span><b>{num(value)}</b></div>{/each}{/if}
  </div>
</div>

<style>
  .past {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(330 * var(--u));
    gap: calc(28 * var(--u));
    height: 100%;
    padding-top: calc(4 * var(--u));
  }
  .side {
    min-height: 0;
    padding-left: calc(28 * var(--u));
    overflow-y: auto;
    border-left: 1px solid var(--line-strong);
  }
  .side div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    height: calc(56 * var(--u));
    border-top: 1px solid var(--line);
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .side div:first-child {
    border: 0;
  }
  span {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    flex: none;
    font: 600 calc(17.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  h3 {
    margin: calc(20 * var(--u)) 0 calc(4 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
</style>
