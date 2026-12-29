<script>
  import Empty from "../Empty.svelte";
  import Head from "../Head.svelte";
  import Writers from "../Writers.svelte";
  import Finder from "./Finder.svelte";
  import Record from "./Record.svelte";
  import { admin, begin, leave } from "../../lib/admin.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { t, ui } from "../../lib/ui.svelte.js";

  let { close } = $props();

  const page = ui.page;
  const WRITER_DAYS = 30;

  begin();

  // Escape goes back one step first
  export function back() {
    if (admin.bill !== null) admin.bill = null;
    else if (admin.record) leave();
    else return false;
    return true;
  }
</script>

<div class="frame r-win r-lit">
  <Head icon="scales" title={t("staff")} {close}>{t("staff_sub")}</Head>
  <Finder />
  <div class="side">
    {#if admin.record}
      <div class="layer" in:dissolve out:dissolve><Record record={admin.record} /></div>
    {:else}
      <section class="layer pane" class:slow={admin.looking} in:dissolve out:dissolve>
        {#if page.writers}
          <div class="bar"><h2>{t("staff_writers")}</h2><span>{fill(t("last_days"), WRITER_DAYS)}</span></div>
          <div class="table"><Writers {page} /></div>
        {:else}
          <Empty icon="person" title={t("staff_choose")} />
        {/if}
      </section>
    {/if}
  </div>
</div>

<style>
  .frame {
    grid-template-columns: calc(342 * var(--u)) calc(840 * var(--u));
    grid-template-rows: auto calc(640 * var(--u));
  }
  .frame > :global(header) {
    grid-column: 1 / -1;
  }
  .side {
    position: relative;
  }
  .layer {
    position: absolute;
    inset: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .layer.slow {
    opacity: 0.55;
    transition-delay: 350ms;
  }
  .pane {
    overflow: hidden;
  }
  .bar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(64 * var(--u));
    padding: 0 calc(20 * var(--u));
    font-size: calc(13 * var(--u));
    color: var(--muted);
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .table {
    height: calc(100% - 64 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .layer {
      transition: none;
    }
  }
</style>
