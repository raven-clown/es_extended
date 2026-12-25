<script>
  import { untrack } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Every from "./Every.svelte";
  import Keys from "./Keys.svelte";
  import PickAccount from "./PickAccount.svelte";
  import Slide from "./Slide.svelte";
  import Sum from "./Sum.svelte";
  import { account, bank, byNumber, lookUp, money, nameOf, newRef, pay, repeat, unsure, waits, whyText } from "../../lib/bank.svelte.js";
  import { can, number, phone, say, t } from "../../lib/phone.svelte.js";

  // to = { by, value, name, picture, amount, note, fixed, run }. fixed: only this amount, run pays another way than the bank app. ondone gets the payment as a row of the history, or { repeats, next, own, waiting }
  let { to, ondone, onclose } = $props();
  let from = $state(bank.at);
  let typed = $state(to.amount ? String(to.amount) : "");
  let note = $state(to.note || "");
  let who = $state(null);
  let fee = $state(null);
  let problem = $state("");
  let lost = $state("");
  let busy = $state(false);
  let choosing = $state(false);
  let every = $state(null);
  let times = $state(0);
  let timing = $state(false);
  let ref = newRef();
  // The money may have left with this one, so whatever is said afterwards it stays the same payment
  let doubt = null;
  // Paid from where the player stands, at a sign or at the shop of a player
  const stands = to.by === "sign" || to.by === "shop";
  const repeats = $derived(can("schedules") && bank.schedule && !to.fixed && !to.run && !stands);

  const mine = $derived(byNumber(from));
  const amount = $derived(Number(typed) || 0);
  const short = $derived(!!mine && mine.balance !== null && amount + (fee || 0) > mine.balance);
  const ready = $derived(!!who && amount > 0 && fee !== null && !problem && !short && !lost);

  // The bank says who it is, what it costs and whether it is allowed. The last question wins
  let turn = 0;
  let looks = $state(0);
  $effect(() => {
    const [account_, sum] = [from, amount];
    looks;
    const mineTurn = ++turn;
    const known = untrack(() => who);
    ref = newRef();
    fee = null;
    problem = "";
    lost = "";
    const timer = setTimeout(async () => {
      const { value, why, extra } = await lookUp(account_, to, sum);
      if (mineTurn !== turn) return;
      if (why) {
        if (known) problem = whyText(why, extra);
        else lost = whyText(why, extra);
        return;
      }
      who = { number: value[0], person: value[1] || null, own: value[2] };
      fee = value[3];
    }, known ? 320 : 0);
    return () => clearTimeout(timer);
  });
  $effect(() => {
    note;
    ref = newRef();
  });

  async function send() {
    if (!ready || busy) return;
    busy = true;
    const [sum, target, own] = [amount, who, from];
    const left = mine.balance === null ? null : mine.balance - sum;
    if (every) {
      const got = await repeat(own, to, sum, note.trim(), every, times);
      if (!got.why) return ondone({ repeats: true, next: got.next, own, waiting: got.pending });
      busy = false;
      say(got.text, !waits(got.why));
      return waits(got.why) && onclose();
    }
    const done = await (to.run ? to.run(own, sum, note.trim(), ref) : pay(own, to, sum, note.trim(), ref, target.number));
    if (done.why) {
      busy = false;
      if (waits(done.why)) {
        say(done.text);
        return onclose();
      }
      if (unsure(done.why)) doubt = ref;
      else if (done.why === "shop_changed") looks += 1;
      else if (doubt !== ref) ref = newRef();
      return say(done.text, true);
    }
    ondone({ own, waiting: done.pending, row: { id: done.id, at: Math.floor(Date.now() / 1000), kind: "transfer", amount: -sum, after: left === null ? null : left - done.fee, note: note.trim() || null, number: target.number, person: (stands && to.name) || target.person || to.name || null, fee: done.fee, place: null } });
  }
  const title = $derived(to.name || who?.person || (who ? account(who.number) : to.by === "phone" ? number(to.value) : account(to.value)));
  const under = $derived(who ? [who.person !== title && who.person, account(who.number)].filter(Boolean).join("  ") : "");
</script>

<Page title={t(to.fixed || stands ? "bill_do" : "bank_send")} onback={onclose}>
  <div class="pay">
    <div class="to">
      {#if stands}<i class="rnd shop"><Icon name="shop" size={28} /></i>{:else}<Avatar name={to.name || who?.person || ""} picture={to.picture} icon="bank" size={56} />{/if}
      <span><b class="cut">{title}</b><small class="cut" class:bad={lost}>{lost || under || t("bank_looking")}</small></span>
    </div>

    <Sum value={amount} />
    <p class="says" class:bad={problem || short}>{problem || (short ? t("bank_no_money") : amount && fee !== null ? (fee ? `${t("bank_fee")} ${money(fee)}` : t("bank_free")) : "")}</p>

    <div class="group">
      <Row label={mine ? nameOf(mine) : ""} text={mine ? account(mine.number) : ""} value={mine && !phone.settings.cover && mine.balance !== null ? money(mine.balance) : ""} go={bank.accounts.length > 1} onclick={bank.accounts.length > 1 ? () => (choosing = true) : null}>
        {#snippet lead()}<i class="chip" style:--c={mine?.color}></i>{/snippet}
      </Row>
      {#if !to.fixed}<label class="note"><Icon name="edit" size={20} /><input bind:value={note} maxlength={bank.note} placeholder={t("bank_note_hint")} disabled={busy} /></label>
        {#if repeats}<div class="repeat"><Row icon="repeat" label={t("repeat_it")} value={every ? [t(`repeat_${every}`), times && t("repeat_count", times)].filter(Boolean).join(", ") : t("repeat_never")} go disabled={busy} onclick={() => (timing = true)} /></div>{/if}
      {:else if note}<Row icon="note" label={note} />{/if}
    </div>

    {#if !to.fixed}<Keys bind:value={typed} still={busy} low={!!repeats} />{/if}
    <Slide label={amount ? t(every ? "repeat_slide" : "bank_slide", money(amount)) : t("bank_amount")} disabled={!ready} {busy} onsend={send} />
  </div>
</Page>

{#if timing}<Every bind:every bind:times onclose={() => (timing = false)} />{/if}
{#if choosing}<PickAccount title={t("bank_from")} at={from} onpick={(v) => (from = v)} onclose={() => (choosing = false)} />{/if}

<style>
  .pay {
    display: grid;
    gap: 12px;
  }
  .to {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 2px 6px;
  }
  .to span {
    flex: 1;
    min-width: 0;
  }
  .to b {
    display: block;
    font: 600 calc(19px * var(--t)) / 1.4 var(--head);
  }
  .to small {
    display: block;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
    white-space: pre;
  }
  .to small.bad {
    white-space: normal;
  }
  .says {
    min-height: 24px;
    margin-top: -8px;
    text-align: center;
    color: var(--tx2);
  }
  .bad {
    color: var(--red) !important;
  }
  .note {
    display: flex;
    align-items: center;
    gap: 13px;
    height: 54px;
    padding: 0 16px 0 23px;
    border-top: 1px solid var(--line);
    color: var(--tx3);
  }
  .repeat {
    border-top: 1px solid var(--line);
  }
  .shop {
    flex: none;
    width: 56px;
    height: 56px;
    color: #fff;
    background: linear-gradient(#36bcff, #0a7fd6);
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
