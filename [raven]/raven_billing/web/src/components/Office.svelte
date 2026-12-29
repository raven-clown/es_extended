<script>
  import Case from "./Case.svelte";
  import Debtors from "./Debtors.svelte";
  import Head from "./Head.svelte";
  import Income from "./Income.svelte";
  import Segmented from "./Segmented.svelte";
  import Writers from "./Writers.svelte";
  import { money, t, ui } from "../lib/ui.svelte.js";
  import { fill } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";

  let { close } = $props();

  const page = ui.page;
  const WRITER_DAYS = 30;

  const tabs = [
    page.debtors && { name: "debtors", label: t("tab_debtors"), view: Debtors },
    page.income && { name: "income", label: t("tab_income"), view: Income },
    page.writers && { name: "writers", label: t("tab_writers"), view: Writers },
  ].filter(Boolean);
  let tab = $state(tabs[0]?.name);
  const at = $derived(tabs.findIndex((entry) => entry.name === tab));

  export function back() {
    return false;
  }
</script>

<div class="frame r-win r-lit" class:left={!page.disputes} class:right={!tabs.length}>
  <Head icon="scales" title={page.agency} {close}>{t("office")}</Head>

  {#if tabs.length}
    <section class="pane">
      <div class="bar">
        {#if tabs.length > 1}<Segmented items={tabs} value={tab} onchange={(name) => (tab = name)} />{:else}<h2>{tabs[0].label}</h2>{/if}
        <span class="sum">
          {#key tab}
            <span in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>
              {#if tab === "writers"}{fill(t("last_days"), WRITER_DAYS)}{:else if tab === "debtors" && page.income}{t("still_open")} <b>{money(page.open)}</b>{:else if tab === "income"}{t("waits_here")} <b>{money(page.held)}</b>{/if}
            </span>
          {/key}
        </span>
      </div>
      <div class="t-page-slide pages">
        {#each tabs as entry, i (entry.name)}
          <div class="t-page" class:is-on={i === at} style="--t-page-from-x:calc(var(--page-slide-distance) * {i < at ? -1 : 1})" inert={i !== at}><entry.view {page} /></div>
        {/each}
      </div>
    </section>
  {/if}
  {#if page.disputes}<section class="pane"><Case {page} /></section>{/if}
</div>

<style>
  .frame {
    width: calc(1210 * var(--u));
    height: calc(730 * var(--u));
    grid-template-rows: auto minmax(0, 1fr);
    grid-template-columns: minmax(0, 1fr) calc(420 * var(--u));
  }
  .frame > :global(header) {
    grid-column: 1 / -1;
  }
  .frame.left {
    width: calc(776 * var(--u));
    grid-template-columns: minmax(0, 1fr);
  }
  .frame.right {
    width: calc(452 * var(--u));
    grid-template-columns: minmax(0, 1fr);
  }
  .pane {
    position: relative;
    display: flex;
    flex-direction: column;
    overflow: hidden;
  }
  .bar {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    height: calc(64 * var(--u));
    padding: 0 calc(20 * var(--u)) 0 calc(14 * var(--u));
  }
  .bar :global(.t-tabs) {
    width: calc(340 * var(--u));
  }
  h2 {
    margin: 0 0 0 calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  .sum {
    flex: 1 1 0;
    min-width: 0;
    display: grid;
    justify-items: end;
    font-size: calc(13 * var(--u));
    color: var(--muted);
  }
  .sum > span {
    grid-area: 1 / 1;
    white-space: nowrap;
  }
  .sum b {
    margin-left: calc(5 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .pages {
    flex: 1 1 0;
    min-height: 0;
  }
</style>
