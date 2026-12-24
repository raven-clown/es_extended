<script>
  import Icon from "./Icon.svelte";
  import { bank, money, read, t } from "../lib/bank.svelte.js";
  import { num, when } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  let { book, number, older = () => read(number, true) } = $props();

  const now = $derived.by(() => {
    void book?.rows;
    return Date.now() / 1000;
  });
  const rows = $derived(
    (book?.rows ?? []).map((row, i, list) => {
      const time = when(row.at, now, bank.months, { today: t("today"), yesterday: t("yesterday") });
      const day = time.today ? t("today") : time.day;
      const before = list[i - 1] ? when(list[i - 1].at, now, bank.months, { today: t("today"), yesterday: t("yesterday") }) : null;
      return { ...row, time: time.time, day, first: !before || (before.today ? t("today") : before.day) !== day };
    }),
  );

  function roll(e) {
    const node = e.currentTarget;
    if (node.scrollHeight - node.clientHeight - node.scrollTop < 240) older();
  }

  const show = (row) => (bank.slip = { row, account: bank.accounts.find((account) => account.number === number) });

  const under = (row) => [row.time, row.person ?? row.other, row.who !== row.person && row.who, row.note, row.where].filter(Boolean).join(", ");
</script>

{#key number}
  <div class="rows" onscroll={roll} use:more in:dissolve>
    {#if !book?.ready}
      {#each { length: 6 } as _, i (i)}<div class="row ghost" style="--i:{i}"><i class="ic"></i><i></i><i class="short"></i></div>{/each}
    {:else if book.error && !book.rows.length}
      <p class="bad">{book.error}</p>
    {:else}
      {#each rows as row (row.id)}
        {#if row.first}<h4>{row.day}</h4>{/if}
        <svelte:element this={bank.features.slip ? "button" : "div"} type={bank.features.slip ? "button" : undefined} class="row" class:into={row.amount >= 0} onclick={bank.features.slip ? () => show(row) : undefined} role={bank.features.slip ? undefined : "listitem"}>
          <span class="ic"><Icon name={row.kind === "transfer" && row.amount >= 0 ? "deposit" : row.kind} /></span>
          <span class="what"><b>{row.label}</b><em title={under(row)}>{under(row)}</em></span>
          <span class="sum"><b>{row.amount >= 0 ? "+" : "-"}{num(Math.abs(row.amount))}</b>{#if row.after != null}<em>{t("left")} {money(row.after)}</em>{/if}</span>
        </svelte:element>
      {:else}
        <p>{t("no_history")}</p>
      {/each}
      {#if rows.length > 8 && !book.more}<p class="over">{t("no_more")}</p>{/if}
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
  h4 {
    margin: calc(8 * var(--u)) calc(8 * var(--u)) calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--muted);
  }
  h4:first-child {
    margin-top: 0;
  }
  .row {
    width: 100%;
    border: 0;
    background: none;
    color: inherit;
    font: inherit;
    text-align: left;
    display: grid;
    grid-template-columns: calc(34 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(8 * var(--u));
    border-radius: calc(10 * var(--u));
    transition: background-color var(--dur-fast) var(--ease);
  }
  button.row {
    cursor: pointer;
  }
  .row:hover {
    background: rgba(255, 255, 255, 0.045);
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
  .into .ic {
    background: rgba(62, 207, 142, 0.13);
    color: var(--ok);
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
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .sum {
    text-align: right;
  }
  .sum b {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
  }
  .into .sum b {
    color: var(--money);
  }
  p {
    margin: 0;
    padding: calc(44 * var(--u)) 0;
    text-align: center;
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
  }
  .over {
    padding: calc(16 * var(--u)) 0;
    font-size: calc(12.5 * var(--u));
    color: var(--faint);
  }
  .bad {
    color: #ff9c9c;
  }
  .ghost i {
    height: calc(12 * var(--u));
    border-radius: calc(4 * var(--u));
    background: rgba(255, 255, 255, 0.06);
    animation: wait 1000ms ease-in-out calc(var(--i) * 60ms) infinite;
  }
  .ghost .ic {
    height: calc(34 * var(--u));
    border-radius: calc(9 * var(--u));
  }
  .ghost .short {
    width: calc(64 * var(--u));
  }
  @keyframes wait {
    50% {
      opacity: 0.45;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .ghost i {
      animation: none;
    }
  }
</style>
