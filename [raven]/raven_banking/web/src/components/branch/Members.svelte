<script>
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import { bank, dateOf, money, t, tight } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { nameOf } from "../../lib/people.js";
  import { more } from "../../lib/scroll.js";

  let { account, book, chosen = null, choose, pay = null, paying = false, still = false } = $props();

  const brief = (n) => tight(n, 1e6);
  const words = $derived({ none: t("no_rights"), own: t("own_rights") });
  const people = $derived((book?.rows ?? []).filter((row) => row.role));
  const others = $derived((book?.rows ?? []).filter((row) => !row.role));

  function under(row) {
    if (row.role === "owner") return t("role_owner");
    if (account.equal) return t(row.role === "invited" ? "role_invited" : "role_partner");
    const limits = [row.once && `${t("once")} ${brief(row.once)}`, row.day && `${t("a_day")} ${brief(row.day)}`];
    return [row.role === "invited" && t("role_invited"), nameOf(row.rights ?? 0, bank.rights, words), ...limits, row.till && fill("%s %s", t("until_day"), dateOf(row.till))].filter(Boolean).join(", ");
  }
</script>

{#snippet line(row, grade)}
  <button type="button" class="row" class:on={chosen === (grade ? `g${row.grade}` : row.uid)} disabled={row.fixed || (account.equal && row.role !== "invited")} onclick={() => choose(row)}>
    {#if grade}<span class="ic">{row.grade}</span>{:else}<Face name={row.person} size={34} />{/if}
    <span class="what"><b>{grade ? row.name : row.me ? t("you") : row.person}</b>{#if grade || row.role}<em>{under(row)}</em>{/if}</span>
    {#if !grade && (row.into || row.out)}
      <span class="sums">{#if row.into}<i class="into" title="{t('paid_in')} {money(row.into)}">+{brief(row.into)}</i>{/if}{#if row.out}<i title="{t('took_out')} {money(row.out)}">-{brief(row.out)}</i>{/if}</span>
    {/if}
    {#if !still}<span class="go">{#if !(row.fixed || (account.equal && row.role !== "invited"))}<Icon name="right" size={14} />{/if}</span>{/if}
  </button>
{/snippet}

{#key account?.number}
  <div class="rows" class:still use:more in:dissolve>
    {#if !book?.ready}
      {#each { length: 5 } as _, i (i)}<div class="row ghost" style="--i:{i}"><i class="ic"></i><i></i><i class="short"></i></div>{/each}
    {:else if book.error}
      <p class="bad">{book.error}</p>
    {:else}
      {#if pay}
        <button type="button" class="row" class:on={paying} onclick={pay}>
          <span class="ic"><Icon name="people" /></span>
          <span class="what"><b>{t("pay_all")}</b></span>
          <span class="go"><Icon name="right" size={14} /></span>
        </button>
      {/if}
      {#if book.grades.length}
        <h4>{t("grades")}</h4>
        {#each book.grades as row (row.grade)}{@render line(row, true)}{/each}
      {/if}
      {#if people.length}
        {#if book.grades.length}<h4>{t("people")}</h4>{/if}
        {#each people as row (row.uid)}{@render line(row, false)}{/each}
      {/if}
      {#if others.length}
        <h4>{t(account.job || account.gang ? "others_job" : "others")}</h4>
        {#each others as row (row.uid)}{@render line(row, false)}{/each}
      {/if}
      {#if !book.grades.length && book.rows.length < (account.gang ? 1 : 2)}<p>{t("nobody")}</p>{/if}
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
    margin: calc(12 * var(--u)) calc(8 * var(--u)) calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--muted);
  }
  h4:first-child {
    margin-top: 0;
  }
  .still .row {
    grid-template-columns: calc(34 * var(--u)) minmax(0, 1fr) auto;
  }
  .row {
    width: 100%;
    display: grid;
    grid-template-columns: calc(34 * var(--u)) minmax(0, 1fr) auto calc(16 * var(--u));
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(54 * var(--u));
    padding: 0 calc(8 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:disabled {
    cursor: default;
  }
  .row:hover:not(:disabled):not(.ghost) {
    background-color: rgba(255, 255, 255, 0.05);
  }
  .row.on {
    background-color: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .ic {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(9 * var(--u));
    background: rgba(255, 255, 255, 0.07);
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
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
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .sums {
    display: grid;
    justify-items: end;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1.55;
    color: var(--text-2);
  }
  .sums i {
    font-style: normal;
  }
  .sums .into {
    color: var(--money);
  }
  .go {
    grid-column: 4;
    color: var(--faint);
  }
  p {
    margin: 0;
    padding: calc(36 * var(--u)) 0;
    text-align: center;
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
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
    border-radius: 50%;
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
