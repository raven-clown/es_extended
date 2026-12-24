<script>
  import Icon from "../Icon.svelte";
  import { account, money } from "../../lib/bank.svelte.js";
  import { DONE, REFUSED, bills, canMoney, needBill } from "../../lib/bills.svelte.js";
  import { band } from "../../lib/money.js";
  import { can, phone, t } from "../../lib/phone.svelte.js";
  import { ACCOUNT, BILL } from "../../lib/talk.js";

  // The money cards of a chat. who wrote it, to is who gets the money of a slip
  let { kind, v, mine, who, to } = $props();
  $effect(() => {
    if (kind === BILL) needBill(v.id);
  });
  const bill = $derived(kind === BILL ? bills[v.id] : null);
  const states = $derived(bill ? Object.values(bill.people) : []);
  // As many as the message says until the bill is there, so the card keeps its height
  const parts = $derived(bill === null || bill === undefined ? Array(v.count || 1).fill(null) : states);
  const paid = $derived(states.filter((s) => s === DONE).length);
  const own = $derived(bill?.people[phone.me.uid]);
  const calls = $derived(!!bill && own === 0 && !bill.closed && canMoney() && can("transfer"));
  const line = $derived.by(() => {
    if (bill === false) return t("bill_old");
    if (!bill) return "\u00a0";
    if (paid === states.length) return t(paid > 1 ? "bill_all" : "bill_done");
    if (own === DONE) return t("bill_done");
    if (bill.closed) return t("bill_closed");
    if (own === REFUSED || (states.length === 1 && states[0] === REFUSED)) return t("bill_refused");
    if (own !== undefined) return t(calls ? "bill_pay" : "bill_waits");
    return states.length > 1 ? t("bill_count", paid, states.length) : t(mine ? "bill_waits" : "bill_others");
  });
</script>

{#if kind === ACCOUNT}
  <span class="card">
    <svg viewBox="0 0 256 116" preserveAspectRatio="none" aria-hidden="true"><path d={band(v.number, 256, 116)} /></svg>
    <span class="top"><Icon name="bank" size={21} /><b class="cut">{mine ? phone.me.name : who.name}</b></span>
    <strong>{account(v.number)}</strong>
  </span>
{:else if kind === BILL}
  <span class="bill">
    <small><Icon name="bill" size={17} />{t("bill_ask")}</small>
    <strong>{money(v.amount)}</strong>
    {#if v.note}<span class="note">{v.note}</span>{/if}
    <span class="state" class:calls class:over={paid && paid === states.length}>
      {#if parts.length > 1 && parts.length <= 12}<i class="parts">{#each parts as s, i (i)}<em class:on={s === DONE} class:off={s === REFUSED}></em>{/each}</i>{/if}
      <b>{line}</b>{#if calls}<Icon name="next1" size={16} width={2.4} />{/if}
    </span>
  </span>
{:else}
  <span class="slip">
    <span class="seal"><Icon name="check" size={19} width={3} /></span>
    <span><strong>{money(v.amount)}</strong><b class="cut">{t("bank_to_person", to)}</b></span>
    {#if v.note}<span class="note">{v.note}</span>{/if}
    <small>{t("bank_ref")} {v.ref}</small>
  </span>
{/if}

<style>
  .card,
  .bill,
  .slip {
    position: relative;
    display: block;
    width: 256px;
    font-size: calc(14.5px * var(--t));
  }
  strong {
    display: block;
    font: 600 calc(27px * var(--t)) / 1.35 var(--head);
    letter-spacing: -0.4px;
  }
  .card {
    height: 116px;
    padding: 15px 17px;
    color: #fff;
    background: linear-gradient(125deg, #2e3d52, #141b26);
  }
  svg:not([width]) {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    fill: none;
    stroke: rgba(255, 255, 255, 0.13);
  }
  .top {
    position: relative;
    display: flex;
    align-items: center;
    gap: 9px;
  }
  .top b {
    font-weight: 600;
  }
  .card strong {
    position: relative;
    margin-top: 28px;
    font-size: calc(21px * var(--t));
    letter-spacing: 0.4px;
  }
  .bill {
    padding: 12px 6px 6px;
  }
  .bill > *:not(.state) {
    margin-inline: 11px;
  }
  .bill small {
    display: flex;
    align-items: center;
    gap: 7px;
    font-size: calc(14px * var(--t));
    opacity: 0.8;
  }
  .note {
    display: block;
    overflow-wrap: anywhere;
  }
  .state {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 7px 6px;
    margin-top: 10px;
    padding: 9px 13px;
    border-radius: 15px;
    background: rgba(127, 140, 160, 0.18);
  }
  .state b {
    flex: 1;
    font-weight: 600;
  }
  .calls {
    color: #fff;
    background: linear-gradient(180deg, #36bcff, #0a94ee);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
  .parts {
    display: flex;
    gap: 4px;
    width: 100%;
  }
  .parts em {
    flex: 1;
    height: 5px;
    border-radius: 3px;
    background: currentColor;
    opacity: 0.25;
    transition: opacity var(--dur) var(--ease);
  }
  .parts .on {
    opacity: 1;
  }
  .parts .off {
    opacity: 0.1;
  }
  .slip {
    display: grid;
    grid-template-columns: auto 1fr;
    align-items: center;
    gap: 2px 13px;
    padding: 14px 16px 12px;
    color: #17202e;
    background: linear-gradient(#ffffff, #edf1f6);
  }
  .slip strong {
    font-size: calc(23px * var(--t));
  }
  .slip b {
    display: block;
    max-width: 170px;
    font-weight: 500;
  }
  .slip .note {
    grid-column: 1 / -1;
    margin-top: 6px;
  }
  .slip small {
    grid-column: 1 / -1;
    margin-top: 8px;
    padding-top: 8px;
    border-top: 1.5px dashed #c5cedb;
    font-size: calc(12.5px * var(--t));
    color: #5b6779;
  }
  .seal {
    display: grid;
    place-items: center;
    width: 40px;
    height: 40px;
    border-radius: 50%;
    color: #fff;
    background: linear-gradient(#35b981, #15835a);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.4);
  }
</style>
