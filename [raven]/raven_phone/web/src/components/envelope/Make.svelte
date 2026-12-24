<script>
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Segment from "../Segment.svelte";
  import Keys from "../bank/Keys.svelte";
  import PickAccount from "../bank/PickAccount.svelte";
  import Slide from "../bank/Slide.svelte";
  import Cover from "./Cover.svelte";
  import { account, bank, byNumber, money, nameOf, newRef, unsure, waits } from "../../lib/bank.svelte.js";
  import { others } from "../../lib/chats.svelte.js";
  import { feeOf, wrap } from "../../lib/envelopes.svelte.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { GROUP } from "../../lib/talk.js";

  let { room, onclose } = $props();
  const { designs, wish: letters } = phone.cfg.envelopes;
  const rule = bank.envelope;
  const group = room.kind === GROUP;
  const most = group ? Math.max(1, Math.min(rule.shares, others(room).length + (rule.own ? 1 : 0))) : 1;
  let typed = $state("");
  let wish = $state("");
  let from = $state(bank.at);
  let design = $state(designs[0]);
  let shares = $state(most);
  let random = $state(false);
  let choosing = $state(false);
  let busy = $state(false);
  let ref = newRef();
  // The money may have left with this one, so whatever is said afterwards it stays the same envelope
  let doubt = null;
  let fee = $state(0);
  let asking = $state(false);

  const mine = $derived(byNumber(from));
  const amount = $derived(Number(typed) || 0);
  const problem = $derived.by(() => {
    if (amount > rule.most) return t("bank_most", money(rule.most));
    if (mine && mine.balance !== null && amount + fee > mine.balance) return t("bank_no_money");
    return amount && amount < shares ? t("envelope_least", money(shares)) : "";
  });
  let turn = 0;
  $effect(() => {
    const [account_, sum] = [from, amount];
    const now = ++turn;
    asking = sum > 0;
    if (!sum) fee = 0;
    const timer = setTimeout(async () => {
      if (!sum) return;
      const got = await feeOf(account_, sum);
      if (now !== turn) return;
      fee = got || 0;
      asking = false;
    }, 320);
    return () => clearTimeout(timer);
  });
  const costs = $derived(amount && fee ? `${t("bank_fee")} ${money(fee)}` : "");
  const says = $derived.by(() => {
    if (amount && shares > 1 && !random) return t(amount % shares ? "envelope_each_about" : "envelope_each", money(Math.floor(amount / shares)));
    return shares > 1 && random ? t("envelope_random_text") : t("envelope_back", rule.hours);
  });
  $effect(() => {
    [amount, wish, from, design, shares, random];
    ref = newRef();
  });

  async function send() {
    busy = true;
    const got = await wrap(room, from, amount, { shares, random, wish: wish.trim(), design }, ref);
    busy = false;
    if (!got.why) return onclose();
    say(got.text, !waits(got.why));
    if (waits(got.why)) onclose();
    else if (unsure(got.why)) doubt = ref;
    else if (doubt !== ref) ref = newRef();
  }
</script>

<Page title={t("envelope")} onback={onclose}>
  {#snippet foot()}<Slide label={amount ? t("envelope_slide", money(amount)) : t("bank_amount")} disabled={!amount || !!problem || asking} {busy} onsend={send} />{/snippet}
  <div class="make">
    <div class="show"><Cover {design} wide={group ? 262 : 318} open={!busy} paper={money(amount)} blank={!amount}><b class="cut" class:none={!wish}>{wish || t("envelope_wish")}</b></Cover></div>
    {#if designs.length > 1}<div class="looks" role="radiogroup" aria-label={t("envelope_look")}>
      {#each designs as one (one)}<button class="press" class:on={design === one} role="radio" aria-checked={design === one} aria-label={t(`envelope_look_${one}`)} onclick={() => (design = one)}><Cover design={one} wide={62} paper={null} /></button>{/each}
    </div>{/if}
    <p class="says" class:bad={problem}>{problem || [says, costs].filter(Boolean).join("  ")}</p>
    <div class="group">
      {#if group && most > 1}
        <div class="share">
          <button class="rnd press" onclick={() => (shares -= 1)} disabled={busy || shares <= 1} aria-label={t("envelope_fewer")}><Icon name="minus" size={20} width={2.2} /></button>
          <b>{t("envelope_people", shares)}</b>
          <button class="rnd press" onclick={() => (shares += 1)} disabled={busy || shares >= most} aria-label={t("envelope_more")}><Icon name="plus" size={20} width={2.2} /></button>
          {#if rule.random}<div class="way" class:off={shares < 2}><Segment value={random} onchange={(v) => (random = v)} options={[{ value: false, label: t("envelope_even") }, { value: true, label: t("envelope_random") }]} /></div>{/if}
        </div>
      {/if}
      <label class="note"><Icon name="edit" size={20} /><input bind:value={wish} maxlength={letters} placeholder={t("envelope_wish_hint")} disabled={busy} /></label>
      <Row label={mine ? nameOf(mine) : ""} text={mine ? account(mine.number) : ""} value={mine && !phone.settings.cover && mine.balance !== null ? money(mine.balance) : ""} go={bank.accounts.length > 1} onclick={bank.accounts.length > 1 ? () => (choosing = true) : null}>{#snippet lead()}<i class="chip" style:--c={mine?.color}></i>{/snippet}</Row>
    </div>
    <Keys bind:value={typed} still={busy} low />
  </div>
</Page>
{#if choosing}<PickAccount title={t("bank_from")} at={from} onpick={(v) => (from = v)} onclose={() => (choosing = false)} />{/if}

<style>
  .make {
    display: grid;
    gap: 11px;
  }
  .show {
    display: grid;
    justify-items: center;
  }
  .show b {
    font: 600 calc(18px * var(--t)) / 1.5 var(--head);
    transition: opacity var(--dur) var(--ease);
  }
  .show .none {
    opacity: 0.65;
  }
  .looks {
    display: flex;
    justify-content: center;
    gap: 12px;
  }
  .looks button {
    padding: 4px;
    border-radius: 9px;
    box-shadow: 0 0 0 2px transparent;
    transition: box-shadow var(--dur) var(--ease);
  }
  .looks .on {
    box-shadow: 0 0 0 2px var(--link);
  }
  .says {
    min-height: 24px;
    margin: -3px 0;
    text-align: center;
    color: var(--tx2);
  }
  .bad {
    color: var(--red);
  }
  .share {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 12px;
  }
  .share .rnd {
    flex: none;
    width: 38px;
    height: 38px;
    background: var(--card2);
  }
  .share b {
    min-width: 62px;
    text-align: center;
    font-weight: 600;
  }
  .way {
    flex: 1;
    min-width: 0;
    margin-left: 6px;
    transition: opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0.4;
    pointer-events: none;
  }
  .note {
    display: flex;
    align-items: center;
    gap: 13px;
    height: 54px;
    padding: 0 16px 0 23px;
    color: var(--tx3);
  }
  .share + .note {
    border-top: 1px solid var(--line);
  }
  .note + :global(.row) {
    border-top: 1px solid var(--line);
  }
  .note input {
    padding-left: 9px;
    color: var(--tx);
  }
  .chip {
    width: 42px;
    height: 28px;
    border-radius: 7px;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.3), transparent 60%), linear-gradient(rgba(6, 10, 20, 0.2), rgba(6, 10, 20, 0.4)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
</style>
