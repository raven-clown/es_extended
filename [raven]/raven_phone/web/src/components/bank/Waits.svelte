<script>
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Slide from "./Slide.svelte";
  import { account, bank, byNumber, dateOf, judge, money, nameOf } from "../../lib/bank.svelte.js";
  import { fade, fold } from "../../lib/motion.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { clockOf } from "../../lib/rules.js";

  // What waits for a second person
  let { onclose } = $props();
  let open = $state(null);
  let busy = $state("");
  const rows = $derived(bank.waits || []);
  const what = (w) => (w.kind === "payall" ? t("wait_payall", w.people || 0) : w.kind === "withdraw" ? t("wait_withdraw") : t("bank_to_person", w.person || account(w.other)));
  const by = (w) => (w.me ? t("wait_mine") : w.who ? t("wait_by", w.who) : "");
  const own = (w) => byNumber(w.number);
  const end = (w) => `${dateOf(w.till)} ${clockOf(w.till * 1000, phone.settings?.hour24 !== false)}`;

  async function answer(yes) {
    if (busy) return;
    const one = open;
    busy = yes ? "yes" : "no";
    const { why, text } = await judge(one.id, yes);
    if (why) say(text, true);
    else say(t(yes ? "wait_done" : one.me ? "wait_taken" : "wait_refused"));
    if (!why || !bank.waits?.some((w) => w.id === one.id)) open = null;
    busy = "";
  }
</script>

<Page title={t("waits")} onback={onclose}>
  <div class="over">
    <div class="group">
      {#each rows as w (w.id)}<div out:fold={{}}><Row label={what(w)} text={by(w)} value={money(w.amount)} go onclick={() => (open = w)}>{#snippet lead()}<i class="rnd mark"><Icon name={w.kind === "withdraw" ? "out" : w.kind === "payall" ? "people" : w.kind === "schedule" ? "repeat" : "send"} size={20} width={2} /></i>{/snippet}</Row></div>{/each}
    </div>
    {#if !rows.length}<div in:fade={{}}><Empty icon="check" title={t("waits_none")} text={t("waits_none_text")} /></div>{/if}
  </div>
</Page>

{#if open}
  <Sheet onclose={() => !busy && (open = null)}>
    <div class="head"><p>{by(open)}</p><strong>{money(open.amount)}</strong><p>{what(open)}</p></div>
    <div class="group">
      <Row label={t("bank_from")} text={account(open.number)} value={own(open) ? nameOf(own(open)) : ""} />
      {#if open.other}<Row label={t("bank_to")} text={account(open.other)} value={open.person || ""} />{/if}
      {#if open.every}<Row label={t("repeat_it")} value={t(`repeat_${open.every}`)} />{/if}
      {#if open.note}<Row label={t("bank_note")} value={open.note} />{/if}
      <Row label={t("wait_till")} value={end(open)} />
    </div>
    <div class="do">
      {#if open.me}<p class="hint">{t("wait_mine_text")}</p><button class="btn press" disabled={!!busy} onclick={() => answer(false)}>{t("wait_take")}</button>
      {:else}<Slide label={t("wait_yes")} busy={busy === "yes"} doing={t("wait_sending")} onsend={() => answer(true)} /><button class="btn press quiet" disabled={!!busy} onclick={() => answer(false)}>{t("wait_no")}</button>{/if}
    </div>
  </Sheet>
{/if}

<style>
  .over {
    display: grid;
    align-items: start;
  }
  .over > * {
    grid-area: 1 / 1;
    min-width: 0;
  }
  .group > div + div {
    border-top: 1px solid var(--line);
  }
  .mark {
    width: 42px;
    height: 42px;
    color: var(--tx2);
    background: var(--card2);
  }
  .head {
    padding: 4px 10px 16px;
    text-align: center;
    color: var(--tx2);
  }
  strong {
    display: block;
    font: 600 46px / 1.3 var(--head);
    letter-spacing: -1px;
    color: var(--tx);
  }
  .do {
    display: grid;
    gap: 8px;
    margin-top: 16px;
  }
  .hint {
    margin: 0 10px 4px;
    text-align: center;
  }
  .quiet {
    color: var(--tx2);
    background: none;
    box-shadow: none;
  }
</style>
