<script>
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, money, t } from "../../lib/bank.svelte.js";
  import { copyText } from "../../lib/copy.js";
  import { fill } from "../../lib/format.js";

  let { record } = $props();

  let copied = $state(null);
  let timer = 0;

  const account = $derived(record.account);
  const inside = $derived(record.people.rows.filter((row) => row.role && row.role !== "invited").length);
  const date = $derived.by(() => {
    if (!account.opened) return t("admin_unknown");
    const day = new Date(account.opened * 1000);
    return `${day.getDate()} ${bank.months[day.getMonth()] ?? day.getMonth() + 1} ${day.getFullYear()}`;
  });
  const facts = $derived([
    !account.job && !account.gang && { name: t("admin_player"), value: account.id ? fill(t("admin_id"), account.id) : t("admin_away"), here: Boolean(account.id) },
    { name: t("admin_opened"), value: date },
    !account.gang && { name: t(account.job ? "grades" : "members"), value: account.job ? record.people.grades.length : inside },
    bank.features.pin && { name: t("pin"), value: t(account.coded ? "admin_has_pin" : "admin_no_pin") },
    { name: t(account.job ? "admin_job" : "admin_owner"), value: account.job ?? account.owner, copy: "owner", long: true },
  ].filter(Boolean));

  function copy(what, text) {
    copyText(text);
    copied = what;
    clearTimeout(timer);
    timer = setTimeout(() => (copied = null), 1400);
  }
</script>

<div class="facts">
  <div class="who">
    {#if account.job || account.gang}<span class="ic"><Icon name={account.gang ? "people" : "badge"} size={28} /></span>{:else}<Face name={account.person ?? account.owner} size={58} />{/if}
    <div class="names">
      <h3>{account.person ?? account.owner}</h3>
      <p>
        <span>{account.name ? `${account.name}, ${account.label}` : account.label}</span>
        <button type="button" onclick={() => copy("number", account.text)} aria-label="{t('copy')} {account.text}">{account.text}<Icon name={copied === "number" ? "check" : "copy"} size={13} /></button>
      </p>
    </div>
    <div class="sum">
      <b>{#if account.balance == null}{t("admin_unknown")}{:else}<SubtleNumber value={account.balance} format={money} />{/if}</b>
      <span class="state">
        <i class:on={account.frozen == null && !account.closed}>{t("balance")}</i>
        <i class="bad" class:on={account.frozen != null}><Icon name="close" size={13} />{t("frozen")}</i>
        <i class:on={account.closed && account.frozen == null}>{t("admin_closed")}</i>
      </span>
    </div>
  </div>
  <dl>
    {#each facts as fact (fact.name)}
      <div class:long={fact.long}>
        <dt>{fact.name}</dt>
        <dd title={fact.long ? fact.value : undefined}>
          {#if fact.here}<i class="here"></i>{/if}<span>{fact.value}</span>
          {#if fact.copy}<button type="button" onclick={() => copy(fact.copy, fact.value)} aria-label="{t('copy')} {fact.value}"><Icon name={copied === fact.copy ? "check" : "copy"} size={13} /></button>{/if}
        </dd>
      </div>
    {/each}
  </dl>
</div>

<style>
  .facts {
    height: 100%;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    padding: calc(4 * var(--u)) calc(6 * var(--u)) calc(2 * var(--u));
  }
  .who {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(15 * var(--u));
  }
  .ic {
    width: calc(58 * var(--u));
    height: calc(58 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(13 * var(--u));
    background: rgba(255, 255, 255, 0.08);
    color: var(--text-2);
  }
  .names {
    min-width: 0;
  }
  h3,
  p {
    margin: 0;
  }
  h3,
  p span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  h3 {
    font-family: var(--font-head);
    font-size: calc(21 * var(--u));
    font-weight: 600;
    line-height: 1.45;
  }
  p {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  button {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
    padding: 0;
    border: 0;
    background: none;
    color: var(--text-2);
    font-size: calc(13.5 * var(--u));
    white-space: nowrap;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  button:hover {
    color: var(--text);
  }
  .sum {
    display: grid;
    justify-items: end;
  }
  .sum b {
    font-family: var(--font-head);
    font-size: calc(29 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    letter-spacing: -0.01em;
    white-space: nowrap;
  }
  .state {
    display: grid;
    justify-items: end;
    font-size: calc(13 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  .state i {
    grid-area: 1 / 1;
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    font-style: normal;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .state i.on {
    opacity: 1;
  }
  .state .bad {
    color: #ff9c9c;
  }
  dl {
    display: flex;
    gap: calc(28 * var(--u));
    margin: 0;
    padding-top: calc(11 * var(--u));
    border-top: calc(1 * var(--u)) solid var(--line);
  }
  dl .long {
    flex: 1 1 0;
    min-width: 0;
  }
  dt {
    font-size: calc(12 * var(--u));
    line-height: 1.5;
    color: var(--muted);
    white-space: nowrap;
  }
  dd {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    margin: 0;
    font-size: calc(13.5 * var(--u));
    font-weight: 500;
    line-height: 1.6;
    white-space: nowrap;
  }
  dd span {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .here {
    width: calc(7 * var(--u));
    height: calc(7 * var(--u));
    border-radius: 50%;
    background: var(--ok);
  }
  @media (prefers-reduced-motion: reduce) {
    .state i {
      transition: none;
    }
  }
</style>
