<script>
  import Empty from "./Empty.svelte";
  import Face from "./Face.svelte";
  import { money, t } from "../lib/ui.svelte.js";
  import { num } from "../lib/format.js";
  import { heights } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { page } = $props();

  const bars = heights(page.writers.map((row) => row.sum));
  const share = (part, whole) => (whole > 0 && part > 0 ? `${Math.round((part / whole) * 100)}%` : "");
</script>

{#if page.writers.length}
  <div class="table cols"><span>{t("writer")}</span><span class="n">{t("wrote")}</span><span class="n">{t("sum")}</span><span class="n">{t("wrong")}</span><span class="n">{t("less")}</span></div>
  <div class="rows fade" use:more>
    {#each page.writers as row, i (i)}
      <div class="table">
        <span class="who"><Face name={row.name} size={32} /><span><b class="cut">{row.name}{#if row.agency}<small>{row.agency}</small>{/if}</b><span class="r-bar"><i style="transform:translateX({bars[i] * 100 - 100}%)"></i></span></span></span>
        <span class="n">{num(row.count)}</span>
        <strong class="n">{money(row.sum)}</strong>
        <span class="n"><em>{share(row.cancelled, row.count)}</em>{num(row.cancelled)}</span>
        <span class="n"><em>{share(row.lowered, row.count)}</em>{num(row.lowered)}</span>
      </div>
    {/each}
  </div>
{:else}
  <Empty title={t("no_writers")} />
{/if}

<style>
  .table {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(60 * var(--u)) calc(124 * var(--u)) calc(92 * var(--u)) calc(92 * var(--u));
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(54 * var(--u));
    padding: 0 calc(20 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .cols {
    height: calc(30 * var(--u));
    border-bottom: calc(1 * var(--u)) solid var(--line);
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .rows {
    height: calc(100% - 30 * var(--u));
    padding-bottom: calc(14 * var(--u));
    overflow-y: auto;
  }
  .rows .table + .table {
    border-top: calc(1 * var(--u)) solid var(--line);
  }
  .n {
    text-align: right;
  }
  .who {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  .who > span:last-child {
    flex: 1 1 0;
    min-width: 0;
  }
  b {
    display: block;
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.5;
    color: var(--text);
  }
  small {
    margin-left: calc(9 * var(--u));
    font-size: calc(12.5 * var(--u));
    font-weight: 400;
    color: var(--muted);
  }
  .r-bar {
    display: block;
    height: calc(5 * var(--u));
    margin-top: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.1);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  em {
    margin-right: calc(8 * var(--u));
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
</style>
