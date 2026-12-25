<script>
  import Icon from "../Icon.svelte";
  import { bank, t } from "../../lib/bank.svelte.js";
  import { when } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { nameOf } from "../../lib/people.js";
  import { more } from "../../lib/scroll.js";

  let { account, book } = $props();

  const ICONS = { opened: "plus", invited: "people", joined: "people", added: "people", owner: "badge", grade: "badge", changed: "settings", settings: "settings", frozen: "close", thawed: "check", asked: "alert", kept: "check", code: "close", locked: "alert", waits: "history", approved: "check", denied: "x", payall: "people", schedule: "repeat", unschedule: "x", gone: "close" };
  const now = $derived.by(() => {
    void book?.rows;
    return Date.now() / 1000;
  });
  const words = $derived({ none: t("no_rights"), own: t("own_rights") });

  function under(row) {
    const time = when(row.at, now, bank.months, { today: t("today"), yesterday: t("yesterday") });
    const rights = row.rights && !account.equal && nameOf(row.rights, bank.rights, words);
    return [`${time.day} ${time.time}`, row.who ?? t("bank"), rights].filter(Boolean).join(", ");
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
            <span class="ic"><Icon name={ICONS[row.kind] ?? "left"} /></span>
            <span class="what"><b>{row.label}{#if row.person || row.text}<i>{row.person ?? row.text}</i>{/if}</b><em>{under(row)}</em></span>
          </div>
        {:else}
          <p>{t("no_events")}</p>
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
    grid-template-columns: calc(34 * var(--u)) minmax(0, 1fr);
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(52 * var(--u));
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
    margin-left: calc(7 * var(--u));
    font-style: normal;
    color: var(--text-2);
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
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
