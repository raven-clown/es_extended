<script>
  import Avatar from "../Avatar.svelte";
  import Sheet from "../Sheet.svelte";
  import PayDue from "./PayDue.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { whoIs } from "../../lib/chats.svelte.js";
  import { isMoving, isPayable } from "../../lib/due.js";
  import { coverDue, dueCards, dues, loadDues } from "../../lib/dues.svelte.js";
  import { can, phone, say, t } from "../../lib/phone.svelte.js";

  // A bill of a chat. Whoever is there can pay it
  let { room, message, sender, onclose } = $props();
  let paying = $state(false);
  if (!dues.list) loadDues();
  const card = $derived(dueCards[message]);
  const who = $derived(whoIs(room, sender));
  const open = $derived(isPayable(card) && can("billingPay") && !!phone.dues);
  const payers = $derived(card.payers.map((one) => ({ ...one, ...(one.uid ? whoIs(room, one.uid) : { name: t("due_payer_other"), picture: null }) })));

  function paid(value) {
    paying = false;
    say(value.waits ? t("due_waits") : t("due_paid", money(value.paid)));
    onclose();
  }
</script>

{#if !paying}<Sheet {onclose}>
  <div class="head">
    <p>{who.me ? t("due_card_mine") : t("due_asks_for", who.name)}</p>
    <strong>{money(isPayable(card) ? card.owed : card.amount)}</strong>
    <p class="what">{[card.label, card.first && card.count > 1 ? `${card.first} ${t("due_more", card.count - 1)}` : card.first].filter(Boolean).join("  ")}</p>
    {#if card.note}<small>{card.note}</small>{/if}
    {#if isMoving(card)}<small>{t("due_waits")}</small>{:else if card.state === "open"}{#if card.owed < card.amount}<small>{t("due_was", money(card.amount))}</small>{/if}{:else}<small class:ok={card.state === "paid"}>{t(`due_state_${card.state}`)}</small>{/if}
  </div>
  {#if payers.length}
    <p class="lead">{t("due_payers")}</p>
    <div class="group people">{#each payers as one, i (i)}<div class="one"><Avatar name={one.me ? phone.me.name : one.name} picture={one.picture} size={38} /><b class="cut">{one.name}</b><span>{money(one.amount)}</span></div>{/each}</div>
  {/if}
  {#if open}<p class="hint">{t("due_back")}</p><button class="btn main press" onclick={() => (paying = true)}>{t("due_pay")}</button>{/if}
</Sheet>{/if}
{#if paying}<PayDue title={card.label || t("dues")} text={who.me ? t("due_state_open") : t("due_for", who.name)} owed={card.owed} part={dues.can.part} run={(amount, from, ref) => coverDue(room.id, message, amount, from, ref)} ondone={paid} onclose={() => (paying = false)} />{/if}

<style>
  .head {
    padding: 4px 10px 14px;
    text-align: center;
    color: var(--tx2);
  }
  strong {
    display: block;
    font: 600 50px / 1.3 var(--head);
    letter-spacing: -1px;
    color: var(--tx);
  }
  .what {
    color: var(--tx);
    white-space: pre-line;
    overflow-wrap: anywhere;
  }
  small {
    display: block;
    margin-top: 4px;
    font-size: calc(14.5px * var(--t));
    overflow-wrap: anywhere;
  }
  .ok {
    color: var(--ok);
    font-weight: 600;
  }
  .people {
    max-height: 290px;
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
    font: 600 calc(16px * var(--t)) / 1.4 var(--head);
  }
  .btn {
    width: 100%;
    margin-top: 12px;
  }
</style>
