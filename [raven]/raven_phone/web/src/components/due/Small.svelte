<script>
  import { onMount } from "svelte";
  import Icon from "../Icon.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { isMoving, isPayable } from "../../lib/due.js";
  import { dueCards, needDue } from "../../lib/dues.svelte.js";
  import { whoIs } from "../../lib/chats.svelte.js";
  import { can, phone, t } from "../../lib/phone.svelte.js";

  // A bill somebody asks to have paid, as a message. v is what the message itself says
  let { room, message, v, mine } = $props();
  onMount(() => room.id && message && needDue(room.id, message));
  const card = $derived(message ? dueCards[message] : null);
  const paid = $derived(card?.state === "paid");
  const calls = $derived(!!card && isPayable(card) && !mine && can("billingPay"));
  const nameOf = (one) => (one.uid ? whoIs(room, one.uid).name : t("due_payer_other"));
  const line = $derived.by(() => {
    if (card === false) return t("due_bill_gone");
    if (!card) return " ";
    if (isMoving(card)) return t("due_moving");
    if (card.state === "open") return calls ? t("due_help") : card.owed < card.amount ? t("due_part_left", money(card.owed)) : t("due_state_open");
    if (!paid || !card.payers.length) return t(`due_state_${card.state}`);
    const first = t("due_payer", nameOf(card.payers[0]));
    return card.payers.length > 1 ? `${first} ${t("due_more_people", card.payers.length - 1)}` : first;
  });
</script>

<span class="shade"><span class="ticket">
  <span class="top"><Icon name="due" size={18} /><b class="cut">{v.label || t("dues")}</b></span>
  <strong>{money(card && isPayable(card) ? card.owed : card?.amount || v.amount)}</strong>
  <span class="about cut">{card?.first || t(mine ? "due_card_mine" : "due_card")}</span>
  <span class="state" class:calls class:paid><b class="cut">{line}</b>{#if calls}<Icon name="next1" size={16} width={2.4} />{:else if paid}<Icon name="check" size={18} width={2.8} />{/if}</span>
</span></span>

<style>
  .shade {
    display: block;
    filter: drop-shadow(0 1px 1px rgba(16, 26, 44, 0.12)) drop-shadow(0 7px 9px rgba(16, 26, 44, 0.1));
  }
  .ticket {
    --cut: radial-gradient(circle at 0 112px, transparent 7px, #000 7.5px) left / 51% 100% no-repeat, radial-gradient(circle at 100% 112px, transparent 7px, #000 7.5px) right / 51% 100% no-repeat;
    position: relative;
    display: block;
    width: 256px;
    height: 164px;
    padding: 14px 18px 0;
    border-radius: 16px;
    color: #17202e;
    font-size: calc(14.5px * var(--t));
    background: linear-gradient(#2c4a78, #2c4a78) top / 100% 5px no-repeat, linear-gradient(#ffffff, #edf1f6);
    -webkit-mask: var(--cut);
    mask: var(--cut);
  }
  .ticket::before {
    content: "";
    position: absolute;
    left: 14px;
    right: 14px;
    top: 111px;
    border-top: 1.5px dashed #b9c3d1;
  }
  .top {
    display: flex;
    align-items: center;
    gap: 8px;
    height: 24px;
    color: #3c5170;
  }
  .top b {
    font-weight: 600;
  }
  strong {
    display: block;
    height: 40px;
    font: 600 30px / 40px var(--head);
    letter-spacing: -0.5px;
  }
  .about {
    display: block;
    height: 24px;
    line-height: 24px;
    color: #5b6779;
  }
  .state {
    position: absolute;
    left: 8px;
    right: 8px;
    bottom: 7px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    height: 38px;
    padding: 0 12px;
    border-radius: 10px;
    transition: color var(--dur) var(--ease);
  }
  .state b {
    font-weight: 600;
  }
  .calls {
    color: #fff;
    background: linear-gradient(180deg, #2ba9f2, #0a80d4);
  }
  .paid {
    color: #15835a;
  }
</style>
