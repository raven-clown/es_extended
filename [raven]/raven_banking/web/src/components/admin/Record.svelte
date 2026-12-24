<script>
  import Segmented from "../Segmented.svelte";
  import History from "../History.svelte";
  import Events from "../branch/Events.svelte";
  import Members from "../branch/Members.svelte";
  import Facts from "./Facts.svelte";
  import Flow from "./Flow.svelte";
  import Freeze from "./Freeze.svelte";
  import { admin, older } from "../../lib/admin.svelte.js";
  import { bank, t } from "../../lib/bank.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  let { record } = $props();

  const PAGES = ["history", "members", "events"];
  const number = $derived(record.account.number);
  const turned = $derived(PAGES.indexOf(admin.view));
  const slow = $derived(admin.looking && admin.chosen !== number);
</script>

<div class="record" class:slow>
  <section class="pane top">
    <div class="stack">{#key number}<div class="layer" in:dissolve out:dissolve={{ leaves: true }}><Facts {record} /></div>{/key}</div>
  </section>
  <div class="low">
    <section class="pane">
      <div class="head"><Segmented small items={PAGES.map((name) => ({ name, label: t(name) }))} value={admin.view} onchange={(name) => (admin.view = name)} /></div>
      <div class="stack">
        {#key number}
          <div class="layer" in:dissolve out:dissolve={{ leaves: true }}>
            {#each PAGES as name, i (name)}
              <div class="page" class:on={i === turned} style="--from:{i < turned ? -1 : 1}" inert={i !== turned}>
                {#if name === "history"}<History book={record.book} {number} {older} />
                {:else if name === "members"}<Members still account={record.account} book={record.people} />
                {:else}<Events account={record.account} book={record.events} />{/if}
              </div>
            {/each}
          </div>
        {/key}
      </div>
    </section>
    <section class="pane">
      <Flow book={record.book} account={record.account} />
      {#if bank.features.holds}<Freeze account={record.account} />{/if}
    </section>
  </div>
</div>

<style>
  .record {
    height: 100%;
    display: grid;
    grid-template-rows: calc(158 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .low {
    min-height: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(318 * var(--u));
    grid-template-rows: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .stack {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
  }
  .layer {
    position: absolute;
    inset: 0;
  }
  .page {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    opacity: 0;
    pointer-events: none;
    transform: translateX(calc(var(--from) * var(--page-slide-distance)));
    transition:
      opacity var(--page-fade-dur) var(--page-fade-ease),
      transform var(--page-slide-dur) var(--page-slide-ease);
  }
  .page.on {
    opacity: 1;
    pointer-events: auto;
    transform: none;
  }
  .stack,
  .low > .pane:last-child {
    transition: opacity var(--dur) var(--ease);
  }
  .slow .stack,
  .slow .low > .pane:last-child {
    opacity: 0.55;
    transition-delay: 350ms;
  }
  @media (prefers-reduced-motion: reduce) {
    .page,
    .stack,
    .low > .pane:last-child {
      transition: none;
    }
  }
</style>
