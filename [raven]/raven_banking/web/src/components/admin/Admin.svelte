<script>
  import Head from "../Head.svelte";
  import Icon from "../Icon.svelte";
  import Finder from "./Finder.svelte";
  import Record from "./Record.svelte";
  import { admin, begin } from "../../lib/admin.svelte.js";
  import { bank, t } from "../../lib/bank.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  let { close } = $props();

  begin();
</script>

<div class="frame r-win r-lit">
  <Head icon="badge" title={bank.title} {close}>{t("admin_sub")}</Head>
  <div class="body">
    <Finder />
    <div class="side">
      {#if admin.record}
        <div class="layer" in:dissolve><Record record={admin.record} /></div>
      {:else}
        <section class="layer pane" out:dissolve>
          <div class="none" class:slow={admin.looking}><span><Icon name="bank" size={34} /></span><p>{t("admin_choose")}</p></div>
        </section>
      {/if}
    </div>
  </div>
</div>

<style>
  .body {
    height: calc(676 * var(--u));
    display: grid;
    grid-template-columns: calc(342 * var(--u)) calc(840 * var(--u));
    grid-template-rows: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .side {
    position: relative;
  }
  .layer {
    position: absolute;
    inset: 0;
  }
  .none {
    margin: auto;
    display: grid;
    justify-items: center;
    gap: calc(14 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .none.slow {
    opacity: 0.4;
    transition-delay: 350ms;
  }
  .none span {
    width: calc(76 * var(--u));
    height: calc(76 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    color: var(--muted);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--line-strong);
  }
  p {
    margin: 0;
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  @media (prefers-reduced-motion: reduce) {
    .none {
      transition: none;
    }
  }
</style>
