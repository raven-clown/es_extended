<script>
  import Icon from "../Icon.svelte";
  import { bank, dateOf, money, send, t } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { account, book } = $props();

  let said = $state(null);

  $effect(() => {
    void account?.number;
    said = null;
  });

  const under = (row) =>
    [t(row.every), fill(t("next_on"), dateOf(row.due)), row.times && fill(t("times_left"), row.times), row.who && fill(t("by_person"), row.who), row.note].filter(Boolean).join(", ");

  async function stop(row) {
    said = null;
    const answer = await send("unschedule", { id: row.id });
    if (!answer.ok && answer.text) said = { id: row.id, text: answer.text };
  }
</script>

{#key account?.number}
  <div class="rows" use:more in:dissolve>
    {#if book?.ready}
      {#if book.error}
        <p class="bad">{book.error}</p>
      {:else}
        {#each book.rows as row (row.id)}
          <div class="row">
            <span class="ic"><Icon name="repeat" /></span>
            <span class="what">
              <b>{row.person ?? row.other}<i>{money(row.amount)}</i></b>
              {#if said?.id === row.id}<em class="bad" role="status">{said.text}</em>{:else if row.misses}<em class="bad">{fill(t("missed"), row.misses)}, {under(row)}</em>{:else}<em>{under(row)}</em>{/if}
            </span>
            {#if row.mine}<button type="button" class="act" disabled={bank.busy} onclick={() => stop(row)}>{t("stop")}</button>{/if}
          </div>
        {:else}
          <p>{t("no_schedules")}</p>
        {/each}
      {/if}
    {/if}
  </div>
{/key}

<style>
  .rows {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
    margin: 0 calc(-6 * var(--u));
    overflow-y: auto;
  }
  .rows:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
  }
  .row {
    display: grid;
    grid-template-columns: calc(34 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(54 * var(--u));
    padding: 0 calc(8 * var(--u));
  }
  .ic {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(9 * var(--u));
    background: rgba(255, 255, 255, 0.06);
    color: var(--text-2);
  }
  .what {
    min-width: 0;
  }
  b,
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  b {
    font-size: calc(13.5 * var(--u));
    font-weight: 500;
  }
  b i {
    margin-left: calc(8 * var(--u));
    font-style: normal;
    font-family: var(--font-head);
    font-weight: 600;
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .act {
    height: calc(32 * var(--u));
    padding: 0 calc(13 * var(--u));
    font-size: calc(12.5 * var(--u));
  }
  p {
    margin: 0;
    padding: calc(44 * var(--u)) 0;
    text-align: center;
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
  }
  .bad {
    color: #ff9c9c;
  }
</style>
