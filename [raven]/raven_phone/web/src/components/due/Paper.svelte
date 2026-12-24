<script>
  import { money } from "../../lib/bank.svelte.js";
  import { isMoving, isSoon } from "../../lib/due.js";
  import { fromText, kindText, leftText } from "../../lib/dues.svelte.js";
  import { fold, stamp } from "../../lib/motion.js";
  import { phone, t } from "../../lib/phone.svelte.js";

  // The bill itself. What happened to it is a stamp on the paper
  let { bill } = $props();
  const date = $derived(new Date(bill.at * 1000).toLocaleString(t("date_locale"), { day: "numeric", month: "short", year: "numeric", hour: "2-digit", minute: "2-digit", hour12: phone.settings?.hour24 === false }));
  const over = $derived(bill.state !== "open" && bill.state !== "asked");
  const moving = $derived(isMoving(bill));
  const paid = $derived(moving ? 0 : bill.amount - bill.owed);
</script>

<div class="paper">
  <article>
    <header>
      <span><h3>{fromText(bill)}</h3><small>{kindText(bill)}</small></span>
      <small>{t("due_no", bill.id)}</small>
    </header>
    <ul>
      {#each bill.reasons as reason, i (i)}<li><span>{reason.label}</span>{#if reason.amount !== null}<i></i><b>{money(reason.amount)}</b>{/if}</li>{/each}
    </ul>
    {#if bill.note}<p>{bill.note}</p>{/if}
    <div class="total">
      {#if over}<div class="stamp" class:paid={bill.state === "paid"} in:stamp={{}}>{t(`due_state_${bill.state}`)}</div>{:else}<span>{t(moving ? "due_waits" : "dues_total")}</span>{/if}
      <span><strong>{money(over || moving ? bill.amount : bill.owed)}</strong>{#if !over && paid > 0}<small out:fold={{}}>{t("due_was", money(bill.amount))}</small>{/if}</span>
    </div>
    <dl>
      {#if bill.until !== null && !over && !moving}<div out:fold={{}} class:soon={isSoon(bill, phone.now)}><dt>{t("due_left")}</dt><dd>{leftText(bill.until)}</dd></div>{/if}
      {#if !over && paid > 0}<div out:fold={{}}><dt>{t("due_paid_part")}</dt><dd>{money(paid)}</dd></div>{/if}
      {#if bill.issuer}<div><dt>{t("due_by")}</dt><dd>{bill.issuer}</dd></div>{/if}
      <div><dt>{t("due_date")}</dt><dd>{date}</dd></div>
    </dl>
  </article>
</div>

<style>
  .paper {
    filter: drop-shadow(0 1px 1px rgba(16, 26, 44, 0.14)) drop-shadow(0 12px 16px rgba(16, 26, 44, 0.16));
  }
  article {
    --soft: #5b6779;
    --cut: radial-gradient(circle at 50% 100%, transparent 6.5px, #000 7px) 0 0 / 20.4px 100%;
    position: relative;
    padding: 22px 24px 32px;
    border-radius: 14px 14px 0 0;
    color: #17202e;
    background: linear-gradient(#2c4a78, #2c4a78) top / 100% 7px no-repeat, linear-gradient(#ffffff, #f1f4f8);
    -webkit-mask: var(--cut);
    mask: var(--cut);
  }
  header {
    display: flex;
    justify-content: space-between;
    gap: 16px;
    padding: 8px 0 14px;
    border-bottom: 2px solid #17202e;
  }
  header > small {
    flex: none;
    margin-top: 4px;
  }
  h3 {
    font: 600 calc(21px * var(--t)) / 1.35 var(--head);
    overflow-wrap: anywhere;
  }
  small {
    display: block;
    font-size: calc(14px * var(--t));
    color: var(--soft);
  }
  ul {
    margin: 14px 0 0;
    padding: 0;
    list-style: none;
  }
  li {
    display: flex;
    align-items: baseline;
    gap: 8px;
    padding: 5px 0;
  }
  li span {
    min-width: 0;
    overflow-wrap: anywhere;
  }
  li i {
    flex: 1;
    min-width: 18px;
    border-bottom: 1.5px dotted #aab4c3;
  }
  b {
    font-weight: 600;
  }
  p {
    margin-top: 8px;
    color: var(--soft);
    overflow-wrap: anywhere;
  }
  .total {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 14px;
    min-height: 70px;
    margin-top: 16px;
    padding-top: 12px;
    border-top: 1.5px dashed #c9d1dc;
  }
  .total > span:first-child {
    font-weight: 600;
  }
  .total > span:last-child {
    text-align: right;
  }
  strong {
    display: block;
    font: 600 36px / 1.25 var(--head);
    letter-spacing: -0.8px;
  }
  dl {
    margin: 12px 0 0;
    font-size: calc(15px * var(--t));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: 18px;
    padding: 4px 0;
  }
  dt {
    flex: none;
    color: var(--soft);
  }
  dd {
    margin: 0;
    min-width: 0;
    text-align: right;
    overflow-wrap: anywhere;
  }
  .soon dt,
  .soon dd {
    color: #c92b32;
    font-weight: 600;
  }
  .stamp {
    flex: none;
    margin-left: 2px;
    padding: 5px 16px 6px;
    border: 3px solid;
    border-radius: 9px;
    color: #6b7686;
    font: 700 calc(24px * var(--t)) / 1.35 var(--head);
    transform: rotate(-9deg);
    opacity: 0.86;
    mix-blend-mode: multiply;
  }
  .stamp.paid {
    color: #15835a;
  }
</style>
