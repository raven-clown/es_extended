<script>
  import Empty from "./Empty.svelte";
  import Face from "./Face.svelte";
  import { money, moreDebtors, t, ui } from "../lib/ui.svelte.js";
  import { fill, num, when } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  let { page } = $props();

  const now = Math.floor(Date.now() / 1000);
  const names = { today: t("today"), yesterday: t("yesterday") };
</script>

{#if page.debtors.length}
  <div class="table cols">
    <span>{t("writer")}</span><span class="n">{t("owes_much")}</span><span class="n">{t("wrote")}</span><span>{t("overdue")}</span><span>{t("oldest")}</span><span>{t("now")}</span>
  </div>
  <div class="rows fade" use:more>
    {#each page.debtors as row (row.uid)}
      <div class="table" in:dissolve>
        <span class="who"><Face name={row.name} size={32} /><b class="cut">{row.name}</b></span>
        <strong class="n">{money(row.owed)}</strong>
        <span class="n">{num(row.count)}</span>
        <span>{row.days === 1 ? t("day") : row.days > 1 ? fill(t("days"), num(row.days)) : t("today")}</span>
        <span class="cut">{when(row.since, now, ui.months, names)}</span>
        <span class="cut" class:here={row.here}>{t(row.here ? "here" : "away")}</span>
      </div>
    {/each}
    {#if page.more}<button type="button" class="act" onclick={moreDebtors}>{t("more")}</button>{/if}
  </div>
{:else}
  <Empty title={t("no_debtors")} hint={t("no_debtors_hint")} />
{/if}

<style>
  .table {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(106 * var(--u)) calc(30 * var(--u)) calc(90 * var(--u)) calc(104 * var(--u)) calc(72 * var(--u));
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
  .table > :nth-child(4) {
    padding-left: calc(18 * var(--u));
  }
  .who {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  b {
    min-width: 0;
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .here {
    color: var(--ok);
  }
  .act {
    width: calc(100% - 40 * var(--u));
    margin: calc(12 * var(--u)) calc(20 * var(--u)) 0;
  }
</style>
