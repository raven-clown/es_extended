<script>
  import { bank, send, t } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { nameOf } from "../../lib/people.js";

  let error = $state(null);

  const words = $derived({ none: t("no_rights"), own: t("own_rights") });
  const rows = $derived([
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

{#each rows as row (row.key)}
  <div class="ask" in:dissolve>
    <b>{row.title}</b>
    <em>{row.under}</em>
    {#if error?.key === row.key && error.text}<span role="status">{error.text}</span>{/if}
    <div>
      <button type="button" class="act" class:go={!row.bad} class:bad={row.bad} disabled={bank.busy} onclick={() => run(row, row.accept)}>{row.yes}</button>
      <button type="button" class="act" disabled={bank.busy} onclick={() => run(row, row.refuse)}>{row.no}</button>
    </div>
  </div>
{/each}

<style>
  .ask {
    flex-shrink: 0;
    padding: calc(11 * var(--u)) calc(12 * var(--u)) calc(12 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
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
  div div {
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
