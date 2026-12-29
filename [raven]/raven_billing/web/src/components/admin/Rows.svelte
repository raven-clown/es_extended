<script>
  import { flip } from "svelte/animate";
  import Empty from "../Empty.svelte";
  import { admin, older } from "../../lib/admin.svelte.js";
  import { fill, when } from "../../lib/format.js";
  import { dissolve, glideTo } from "../../lib/motion.js";
  import { owed, titleOf } from "../../lib/rules.js";
  import { more as edge } from "../../lib/scroll.js";
  import { money, t, ui } from "../../lib/ui.svelte.js";

  let { bills, over, more } = $props();

  const ROW = 62;
  const now = Math.floor(Date.now() / 1000);
  const words = { today: t("today"), yesterday: t("yesterday") };
  const STATES = { asked: "by_answer", paid: "state_paid", cancelled: "state_cancelled", declined: "state_declined", cancelling: "state_turning" };

  const at = $derived(bills.findIndex((bill) => bill.id === admin.bill));
  let last = 0;
  const spot = $derived.by(() => {
    if (at >= 0) last = at;
    return last;
  });
  const about = (bill) => [bill.sender !== titleOf(bill) && bill.sender, fill(t("no"), bill.id), when(bill.closed || bill.at, now, ui.months, words)].filter(Boolean).join(", ");
  const standing = (bill) => (bill.state === "open" ? (bill.fight === "open" ? t("fight_open") : bill.paid > 0 ? fill(t("paid_of"), money(bill.paid), money(bill.amount)) : "") : t(bill.auto && bill.state === "paid" ? "state_auto" : STATES[bill.state]));

  // A bill that was found by its number is in sight
  let list = $state();
  $effect(() => {
    if (at >= 0) list?.querySelectorAll(".row")[at]?.scrollIntoView({ block: "nearest" });
  });

  function onscroll(e) {
    const node = e.currentTarget;
    if (more && node.scrollHeight - node.clientHeight - node.scrollTop < 200) older();
  }
</script>

<div class="list fade" use:edge {onscroll} bind:this={list}>
  <div class="rows" style="height:calc({bills.length * ROW} * var(--u))">
    <span class="mark" class:on={at >= 0} style="transform:translateY(calc({spot * ROW} * var(--u)))"></span>
    {#each bills as bill (bill.id)}
      <button type="button" class="row" class:over aria-pressed={bill.id === admin.bill} onclick={() => (admin.bill = bill.id === admin.bill ? null : bill.id)} animate:flip={glideTo} in:dissolve out:dissolve={{ duration: 90 }}>
        <span class="what"><b class="cut">{titleOf(bill)}</b><em class="cut">{about(bill)}</em></span>
        <span class="sum"><b>{money(bill.state === "open" ? owed(bill) : bill.amount)}</b><em>{standing(bill)}</em></span>
      </button>
    {/each}
  </div>
</div>
{#if !bills.length}<div class="none" in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}><Empty title={t(over ? "no_over" : "no_open")} icon={over ? "bill" : "check"} /></div>{/if}

<style>
  .list {
    height: 100%;
    padding: 0 calc(8 * var(--u)) calc(8 * var(--u));
    overflow-y: auto;
  }
  .rows {
    position: relative;
  }
  .mark {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: calc(62 * var(--u));
    border-radius: calc(14 * var(--u));
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    opacity: 0;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .mark.on {
    opacity: 1;
  }
  .row {
    position: relative;
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(62 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background-color: rgba(255, 255, 255, 0.045);
  }
  .what {
    flex: 1 1 0;
    min-width: 0;
  }
  b,
  em {
    display: block;
    line-height: 1.5;
  }
  b {
    font-size: calc(14 * var(--u));
    font-weight: 500;
  }
  em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .sum {
    flex-shrink: 0;
    text-align: right;
  }
  .sum b {
    font-family: var(--font-head);
    font-size: calc(15.5 * var(--u));
    font-weight: 600;
  }
  .over .sum b {
    color: var(--text-2);
  }
  .none {
    position: absolute;
    inset: 0 0 calc(50 * var(--u));
    pointer-events: none;
  }
  @media (prefers-reduced-motion: reduce) {
    .mark {
      transition: none;
    }
  }
</style>
