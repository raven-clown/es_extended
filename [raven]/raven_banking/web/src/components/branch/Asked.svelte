<script>
  import { bank, dateOf, money, send, t } from "../../lib/bank.svelte.js";
  import { clock, fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { nameOf } from "../../lib/people.js";
  import { more } from "../../lib/scroll.js";

  let error = $state(null);

  const words = $derived({ none: t("no_rights"), own: t("own_rights") });
  const nameOfAccount = (number) => bank.accounts.find((account) => account.number === number)?.name;
  function until(till) {
    const date = new Date(till * 1000);
    const today = date.toDateString() === new Date().toDateString();
    return fill(t("until_time"), today ? clock(date) : `${dateOf(till)} ${clock(date)}`);
  }
  const rows = $derived([
    ...bank.approvals.map((row) => ({
      key: `a${row.id}`, title: `${row.label} ${money(row.amount)}`, more: row.me ? t("you_asked") : fill(t("wants_out"), row.who ?? ""),
      to: [row.person ?? row.other, row.people && fill(t("for_people"), row.people), row.every && t(row.every), row.note].filter(Boolean).join(", "),
      under: [nameOfAccount(row.number), until(row.till)].filter(Boolean).join(", "),
      yes: row.me ? null : t("confirm"), no: t(row.me ? "take_it_back" : "refuse"), accept: () => send("judge", { id: row.id, yes: true }), refuse: () => send("judge", { id: row.id, yes: false }),
    })),
    ...bank.invites.map((row) => ({
      key: `i${row.number}`, title: fill(t("wants_in"), row.person ?? ""), under: [row.name, row.rights && nameOf(row.rights, bank.rights, words)].filter(Boolean).join(", "),
      yes: t("accept"), no: t("decline"), accept: () => send("answer", { number: row.number, yes: true }), refuse: () => send("answer", { number: row.number, yes: false }),
    })),
    ...bank.accounts.filter((account) => account.closing === "theirs").map((account) => ({
      key: `c${account.number}`, title: fill(t("wants_close"), account.person ?? account.with ?? ""), under: account.name,
      yes: t("agree"), no: t("stay"), accept: () => send("closeAccount", { number: account.number }), refuse: () => send("keep", { number: account.number }), bad: true,
    })),
  ]);

  async function run(row, act) {
    error = null;
    const answer = await act();
    if (!answer.ok) error = { key: row.key, text: answer.text };
  }
</script>

{#if rows.length}
<div class="all" use:more>
{#each rows as row (row.key)}
  <div class="ask" in:dissolve>
    <b>{row.title}</b>
    {#if row.more}<em>{row.more}</em>{/if}
    {#if row.to}<em>{row.to}</em>{/if}
    <em>{row.under}</em>
    {#if error?.key === row.key && error.text}<span role="status">{error.text}</span>{/if}
    <div class:one={!row.yes}>
      {#if row.yes}<button type="button" class="act" class:go={!row.bad} class:bad={row.bad} disabled={bank.busy} onclick={() => run(row, row.accept)}>{row.yes}</button>{/if}
      <button type="button" class="act" disabled={bank.busy} onclick={() => run(row, row.refuse)}>{row.no}</button>
    </div>
  </div>
{/each}
</div>
{/if}

<style>
  .all {
    position: relative;
    flex-shrink: 0;
    display: grid;
    gap: calc(8 * var(--u));
    max-height: calc(330 * var(--u));
    overflow-y: auto;
  }
  .all:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
  }
  .ask {
    flex-shrink: 0;
    padding: calc(11 * var(--u)) calc(12 * var(--u)) calc(12 * var(--u));
    border-radius: calc(16 * var(--u));
    background: rgba(var(--accent-rgb), 0.18);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.7);
  }
  b,
  em,
  span {
    display: block;
    line-height: 1.5;
  }
  b {
    font-size: calc(13.5 * var(--u));
    font-weight: 500;
  }
  em {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--text-2);
  }
  span {
    font-size: calc(12.5 * var(--u));
    color: #ff9c9c;
  }
  .ask .one {
    grid-template-columns: 1fr;
  }
  .ask div {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(8 * var(--u));
    margin-top: calc(9 * var(--u));
  }
  .act {
    height: calc(34 * var(--u));
    padding: 0 calc(8 * var(--u));
    font-size: calc(13 * var(--u));
  }
</style>
