<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { argueLeft, leftOf, money, t, ui } from "../lib/ui.svelte.js";
  import { countdown, fill } from "../lib/format.js";
  import { dissolve, fold, unfold } from "../lib/motion.js";
  import { owed, titleOf } from "../lib/rules.js";

  let { bill, pay, answer, argue } = $props();

  const left = $derived(leftOf(bill));
  const need = $derived(owed(bill));
  const asked = $derived(bill.state === "asked");
  const turning = $derived(bill.state === "cancelling");
  const late = $derived(bill.state === "open" && ui.rules.collect && !bill.plan && left <= 0);
  const about = $derived([bill.sender !== titleOf(bill) && bill.sender, bill.who, bill.where, fill(t("no"), bill.id)].filter(Boolean).join(", "));
  const time = $derived(
    turning ? t("state_turning")
    : asked ? fill(t("answer_in"), countdown(left, t("long_left")))
    : bill.plan ? t("split_on")
    : !ui.rules.collect ? t("left_waits")
    : late ? t("left_now")
    : fill(t("left"), countdown(left, t("long_left"))),
  );
</script>

<article class:asked class:turning>
  <div class="top">
    <div class="what">
      <h3>{titleOf(bill)}</h3>
      <p class="cut">{about}</p>
    </div>
    <strong><SubtleNumber value={asked ? bill.amount : need} format={money} /></strong>
  </div>
  {#if bill.note}<blockquote>{bill.note}</blockquote>{/if}
  {#if bill.fight}
    <div class="fight" class:good={bill.fight === "lowered"} in:unfold out:fold><p><Icon name="scales" size={16} /><span>{t(`fight_${bill.fight}`)}{#if bill.verdict}<em>{bill.verdict}</em>{/if}</span></p></div>
  {/if}
  {#if bill.paid > 0}
    <div class="bar"><i style="transform:scaleX({Math.min(1, bill.paid / bill.amount)})"></i></div>
  {/if}
  <div class="foot">
    <div class="facts">
      <span class:late><Icon name={late ? "alert" : bill.plan ? "parts" : "time"} size={15} />{time}</span>
      {#if bill.paid > 0}<span>{fill(t("paid_of"), money(bill.paid), money(bill.amount))}</span>{/if}
      {#if bill.held > 0}<span>{fill(t("held"), money(bill.held))}</span>{/if}
      {#if bill.fee > 0}<span>{fill(t("late_fee"), money(bill.fee))}</span>{/if}
    </div>
    {#if !asked && !turning && argueLeft(bill) > 0}<button type="button" class="act" out:dissolve={{ duration: 90 }} disabled={ui.busy} onclick={argue}>{t("dispute")}</button>{/if}
    {#if asked}
      <button type="button" class="act" disabled={ui.busy} onclick={() => answer(bill, false)}>{t("decline")}</button>
      <button type="button" class="act go" disabled={ui.busy} onclick={() => answer(bill, true)}>{t("accept")}</button>
    {:else if ui.rules.pay && !turning}
      <button type="button" class="act" disabled={need < 1 || ui.busy} onclick={pay}>{t("pay")}</button>
    {/if}
  </div>
</article>

<style>
  article {
    position: relative;
    padding: calc(16 * var(--u)) 0;
  }
  article::before,
  article::after {
    content: "";
    position: absolute;
    transition: opacity var(--dur) var(--ease);
  }
  article::before {
    inset: calc(3 * var(--u)) calc(-12 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--accent-soft);
    opacity: 0;
  }
  article::after {
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(1 * var(--u));
    background: var(--line);
  }
  article.asked::before {
    opacity: 1;
  }
  article.asked::after {
    opacity: 0;
  }
  article > * {
    position: relative;
  }
  article.turning .top {
    opacity: 0.55;
  }
  .top {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: calc(20 * var(--u));
  }
  .what {
    flex: 1 1 0;
    min-width: 0;
  }
  h3 {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    margin: 0;
    overflow: hidden;
    font-family: var(--font-head);
    font-size: calc(15.5 * var(--u));
    font-weight: 600;
    line-height: 1.5;
    overflow-wrap: anywhere;
  }
  p {
    margin: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.25;
    letter-spacing: -0.01em;
  }
  blockquote {
    margin: calc(8 * var(--u)) 0 0;
    padding-left: calc(11 * var(--u));
    border-left: calc(2 * var(--u)) solid var(--line-strong);
    font-size: calc(13 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
    overflow-wrap: anywhere;
  }
  .fight p {
    display: flex;
    gap: calc(8 * var(--u));
    padding-top: calc(9 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  .fight p > :global(svg) {
    margin-top: calc(2 * var(--u));
    color: var(--accent);
  }
  .fight.good p,
  .fight.good p > :global(svg) {
    color: var(--money);
  }
  .fight em {
    display: block;
    font-style: normal;
    color: var(--text-2);
    overflow-wrap: anywhere;
  }
  .bar {
    height: calc(5 * var(--u));
    margin-top: calc(12 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.09);
    overflow: hidden;
  }
  .bar i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transform-origin: 0 50%;
    transition: transform var(--dur) var(--ease);
  }
  .foot {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    margin-top: calc(10 * var(--u));
  }
  .facts {
    flex: 1 1 0;
    min-width: 0;
    display: flex;
    flex-wrap: wrap;
    gap: 0 calc(16 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .facts span {
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .facts .late {
    color: #ff9c9c;
  }
  .act {
    height: calc(36 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    article::before,
    article::after,
    .bar i {
      transition: none;
    }
  }
</style>
