<script>
  import { onMount, untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Keys from "../bank/Keys.svelte";
  import Slide from "../bank/Slide.svelte";
  import Sum from "../bank/Sum.svelte";
  import { money, newRef } from "../../lib/bank.svelte.js";
  import { partOf } from "../../lib/due.js";
  import { dues, loadDues, sourceOf, unsureDue } from "../../lib/dues.svelte.js";
  import { fold } from "../../lib/motion.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";

  // run(amount or null for everything, from, ref) pays. part is whether less than all of it can be paid
  let { title, text: textNow, owed: owedNow, part = false, run, ondone, onclose } = $props();
  let chosen = $state(null);
  let partly = $state(false);
  let typed = $state("");
  let busy = $state(false);
  let choosing = $state(false);
  // What was paid stays on the page while it closes
  let sent = $state(null);
  const owed = $derived(sent ? sent.owed : owedNow);
  const text = $derived(sent ? sent.text : textNow);
  let ref = newRef();
  onMount(() => dues.list || loadDues());

  const wanted = $derived(partOf(typed, owed));
  const amount = $derived(partly ? wanted.amount : owed);
  const enough = (source) => source.balance === null || source.balance >= amount;
  // Until somebody chooses, the first one with enough in it when the page opened
  const from = $derived(dues.sources.find((source) => source.id === chosen) || dues.sources.find((source) => source.balance === null || source.balance >= owed) || dues.sources[0]);
  const problem = $derived(sent ? "" : partly && wanted.over ? t("due_too_much", money(owed)) : from && !enough(from) ? t(from.id === "money" ? "due_no_cash" : "due_no_money") : dues.list && !from ? t("due_account_gone") : "");
  const ready = $derived(!!from && amount > 0 && !problem);
  const covered = $derived(phone.settings?.cover);
  $effect(() => {
    [amount, from?.id];
    if (!untrack(() => busy)) ref = newRef();
  });

  async function send() {
    if (!ready || busy) return;
    busy = true;
    sent = { owed, text };
    chosen = from.id;
    const got = await run(partly && amount < owed ? amount : null, from.id, ref);
    if (!got.why) return ondone(got);
    busy = false;
    sent = null;
    if (!unsureDue(got.why)) ref = newRef();
    say(got.text, true);
  }
</script>

{#snippet foot()}<Slide label={amount ? t("due_slide", money(amount)) : t("due_bad_amount")} disabled={!ready} {busy} doing={t("due_paying")} onsend={send} />{/snippet}

<Page title={t("due_pay")} onback={() => !busy && onclose()} {foot}>
  <div class="to"><i class="rnd"><Icon name="due" size={28} /></i><span><b class="cut">{title}</b><small class="cut">{text}</small></span></div>
  <Sum value={amount} />
  <p class:bad={problem}>{problem || (partly && amount && amount < owed ? t("due_part_left", money(owed - amount)) : "")}</p>
  <div class="group">
    {#if from}{@const own = sourceOf(from)}<Row icon={own.icon} label={own.name} text={own.text || t("due_from")} value={from.balance === null || covered ? "" : money(from.balance)} go={dues.sources.length > 1} disabled={busy} onclick={dues.sources.length > 1 ? () => (choosing = true) : null} />
    {:else}<div class="none"></div>{/if}
    {#if part}<Row icon="edit" label={t("due_amount")} on={partly} disabled={busy} onclick={() => { partly = !partly; typed = ""; }} />{/if}
  </div>
  {#if partly}<div class="keys" transition:fold={{}}><Keys bind:value={typed} still={busy} low /></div>{/if}
</Page>

{#if choosing}
  <Sheet title={t("due_from")} onclose={() => (choosing = false)}>
    <div class="group">
      {#each dues.sources as source (source.id)}{@const own = sourceOf(source)}<Row icon={own.icon} label={own.name} text={own.text} value={source.balance === null || covered ? "" : money(source.balance)} check={source.id === from?.id} onclick={() => { chosen = source.id; choosing = false; }} />{/each}
    </div>
  </Sheet>
{/if}

<style>
  .to {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 2px 6px 12px;
  }
  .to i {
    width: 56px;
    height: 56px;
    color: #fff;
    background: linear-gradient(#5878ad, #1c2d52);
  }
  .to span {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(19px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: block;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
  }
  p {
    min-height: 24px;
    margin: 4px 0 12px;
    text-align: center;
    color: var(--tx2);
  }
  .bad {
    color: var(--red);
  }
  .none {
    height: 63px;
  }
  .keys {
    padding-top: 14px;
  }
</style>
