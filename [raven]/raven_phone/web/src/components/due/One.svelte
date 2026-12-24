<script>
  import { onMount } from "svelte";
  import Confirm from "../Confirm.svelte";
  import Page from "../Page.svelte";
  import PickPeople from "../PickPeople.svelte";
  import Paper from "./Paper.svelte";
  import PayDue from "./PayDue.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { chats, loadChats, roomFace, roomName } from "../../lib/chats.svelte.js";
  import { isPayable } from "../../lib/due.js";
  import { answerDue, dues, fromText, payDue, sendDue } from "../../lib/dues.svelte.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { GROUP } from "../../lib/talk.js";

  let { bill, onback } = $props();
  let paying = $state(false);
  let sending = $state(false);
  let sure = $state(false);
  let busy = $state(false);
  const open = $derived(isPayable(bill));
  const sends = $derived(open && (phone.dues?.pair || phone.dues?.group));
  const groups = $derived(phone.dues?.group ? (chats.list || []).filter((r) => r.kind === GROUP).map((r) => ({ ...r, name: roomName(r), picture: roomFace(r) })) : []);
  onMount(() => phone.dues?.group && !chats.list && loadChats());

  function paid(value) {
    paying = false;
    say(value.waits ? t("due_waits") : t("due_paid", money(value.paid)));
  }
  async function answer(yes) {
    if (busy) return;
    busy = true;
    await answerDue(bill, yes);
    busy = false;
  }
  async function pick(to) {
    if (busy) return;
    busy = true;
    if (await sendDue(to.id || to.number, bill)) sending = false;
    busy = false;
  }
</script>

{#snippet foot()}
  <div class="do" class:two={bill.state === "asked" || (sends && dues.can.pay)}>
    {#if bill.state === "asked"}
      {#if dues.can.answer}<button class="btn main press" disabled={busy} onclick={() => answer(true)}>{t("due_yes")}</button><button class="btn press" disabled={busy} onclick={() => (sure = true)}>{t("due_no_thanks")}</button>{/if}
    {:else if open}
      {#if dues.can.pay}<button class="btn main press" onclick={() => (paying = true)}>{t("due_pay")}</button>{/if}
      {#if sends}<button class="btn press" onclick={() => (sending = true)}>{t("due_send")}</button>{/if}
    {/if}
  </div>
{/snippet}

<Page title={t(`due_kind_${bill.kind}`)} {onback} {foot}><Paper {bill} /></Page>

{#if paying}<PayDue title={fromText(bill)} text={t("due_no", bill.id)} owed={bill.owed} part={dues.can.part} run={(amount, from, ref) => payDue(bill, amount, from, ref)} ondone={paid} onclose={() => (paying = false)} />{/if}
{#if sending}<PickPeople title={t("due_send")} contacts={phone.dues?.pair} extra={groups} extraTitle={t("groups")} onpick={pick} onclose={() => (sending = false)} />{/if}
{#if sure}<Confirm text={t("due_no_text")} yes={t("due_no_thanks")} onyes={() => answer(false)} onclose={() => (sure = false)} />{/if}

<style>
  .do {
    display: grid;
    gap: 10px;
  }
  .btn:not(.main) {
    background: var(--card2);
  }
  :global(.screen.light) .btn:not(.main) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .two {
    grid-template-columns: 1fr 1fr;
  }
</style>
