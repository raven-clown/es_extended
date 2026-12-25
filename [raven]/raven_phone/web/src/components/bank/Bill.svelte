<script>
  import Avatar from "../Avatar.svelte";
  import Confirm from "../Confirm.svelte";
  import Icon from "../Icon.svelte";
  import Sheet from "../Sheet.svelte";
  import { account, money } from "../../lib/bank.svelte.js";
  import { DONE, REFUSED, WAITS, bills, canMoney, refuse, takeBack } from "../../lib/bills.svelte.js";
  import { whoIs } from "../../lib/chats.svelte.js";
  import { can, phone, t } from "../../lib/phone.svelte.js";

  let { id, room, onpay, onclose } = $props();
  let sure = $state(null);
  const bill = $derived(bills[id]);
  const own = $derived(bill.people[phone.me.uid]);
  const mine = $derived(bill.owner === phone.me.uid);
  const people = $derived(Object.entries(bill.people).map(([uid, state]) => ({ state, ...whoIs(room, Number(uid)) })));
  const open = $derived(people.some((p) => p.state !== DONE));
  const label = (state) => t(state === DONE ? "bill_done" : state === REFUSED ? "bill_refused" : bill.closed ? "bill_closed" : "bill_waits");
</script>

<Sheet {onclose}>
  <div class="head">
    <p>{mine ? t("bill_mine") : t("bill_from", whoIs(room, bill.owner).name)}</p>
    <strong>{money(bill.amount)}</strong>
    {#if bill.note}<p class="note">{bill.note}</p>{/if}
    <small>{t("bill_into")} {account(bill.account)}</small>
  </div>
  <div class="group people">
    {#each people as p (p.uid)}
      <div class="one"><Avatar name={p.me ? phone.me.name : p.name} picture={p.picture} size={38} /><b class="cut">{p.name}</b><span class:done={p.state === DONE}>{label(p.state)}{#if p.state === DONE}<Icon name="check" size={18} width={2.6} />{/if}</span></div>
    {/each}
  </div>
  <div class="buttons">
    {#if own !== undefined && own !== DONE && !bill.closed}
      {#if canMoney() && can("transfer")}<button class="btn main press" onclick={onpay}>{t("bill_pay_sum", money(bill.amount))}</button>{/if}
      {#if own === WAITS}<button class="btn press quiet" onclick={() => (sure = "refuse")}>{t("bill_refuse")}</button>{/if}
    {:else if mine && open && !bill.closed}<button class="btn press" onclick={() => (sure = "close")}>{t("bill_close")}</button>{/if}
  </div>
</Sheet>
{#if sure}<Confirm text={t(`bill_${sure}_text`)} yes={t(`bill_${sure}`)} onyes={() => { (sure === "refuse" ? refuse : takeBack)(id); onclose(); }} onclose={() => (sure = null)} />{/if}

<style>
  .head {
    padding: 4px 10px 16px;
    text-align: center;
    color: var(--tx2);
  }
  strong {
    display: block;
    font: 600 50px / 1.3 var(--head);
    letter-spacing: -1px;
    color: var(--tx);
  }
  .note {
    margin-bottom: 4px;
    color: var(--tx);
    overflow-wrap: anywhere;
  }
  .people {
    max-height: 330px;
    overflow: hidden auto;
  }
  .one {
    display: flex;
    align-items: center;
    gap: 13px;
    padding: 9px 16px;
  }
  .one + .one {
    border-top: 1px solid var(--line);
  }
  .one b {
    flex: 1;
    min-width: 0;
    font-weight: 500;
  }
  .one span {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
  }
  .one .done {
    color: var(--ok);
  }
  .buttons {
    display: grid;
    gap: 8px;
    margin-top: 16px;
  }
  .quiet {
    color: var(--tx2);
    background: none;
    box-shadow: none;
  }
</style>
