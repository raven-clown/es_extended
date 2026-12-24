<script>
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Segment from "../Segment.svelte";
  import Keys from "./Keys.svelte";
  import PickAccount from "./PickAccount.svelte";
  import Sum from "./Sum.svelte";
  import { account, bank, byNumber, money, nameOf } from "../../lib/bank.svelte.js";
  import { askFor } from "../../lib/bills.svelte.js";
  import { others, whoIs } from "../../lib/chats.svelte.js";
  import { shareOf } from "../../lib/money.js";
  import { can, phone, t } from "../../lib/phone.svelte.js";
  import { GROUP } from "../../lib/talk.js";

  let { room, onclose } = $props();
  const people = $derived(others(room).map((m) => ({ ...whoIs(room, m.uid), uid: m.uid })));
  const group = $derived(room.kind === GROUP);
  let typed = $state("");
  let note = $state("");
  let into = $state(bank.at);
  let way = $state("each");
  let withMe = $state(true);
  let chosen = $state(null);
  let choosing = $state(false);
  let busy = $state(false);

  const taken = $derived(chosen || (can("split") ? people.map((p) => p.uid) : []));
  const mine = $derived(byNumber(into));
  const total = $derived(Number(typed) || 0);
  const each = $derived(way === "each" || !group ? total : shareOf(total, taken.length + (withMe ? 1 : 0)));
  function press(uid) {
    if (!can("split")) chosen = [uid];
    else chosen = taken.includes(uid) ? taken.filter((v) => v !== uid) : [...taken, uid];
  }
  async function submit() {
    busy = true;
    const ok = await askFor(room, into, each, note.trim(), group ? $state.snapshot(taken) : null);
    busy = false;
    if (ok) onclose();
  }
</script>

<Page title={t("bill_ask")} onback={onclose}>
  {#snippet foot()}<button class="btn main press wide" onclick={submit} disabled={busy || !each || (group && !taken.length)}>{each ? t(group && taken.length > 1 ? "bill_send_each" : "bill_send", money(each)) : t("bank_amount")}</button>{/snippet}
  <div class="ask">
    {#if group && can("split")}<Segment value={way} onchange={(v) => (way = v)} options={[{ value: "each", label: t("bill_each") }, { value: "split", label: t("bill_split") }]} />{/if}
    <Sum value={total} />
    {#if group}
      <div class="faces">
        {#if way === "split"}<button class="press" class:off={!withMe} aria-pressed={withMe} onclick={() => (withMe = !withMe)}><span><Avatar name={phone.me.name} picture={phone.me.picture} size={54} />{#if withMe}<i class="rnd"><Icon name="check" size={13} width={3.2} /></i>{/if}</span><small class="cut">{t("me")}</small></button>{/if}
        {#each people as p (p.uid)}
          {@const on = taken.includes(p.uid)}
          <button class="press" class:off={!on} aria-pressed={on} onclick={() => press(p.uid)}><span><Avatar name={p.name} picture={p.picture} size={54} />{#if on}<i class="rnd"><Icon name="check" size={13} width={3.2} /></i>{/if}</span><small class="cut">{p.name}</small></button>
        {/each}
      </div>
    {/if}
    <div class="group">
      <Row label={mine ? nameOf(mine) : ""} text={mine ? account(mine.number) : ""} value={t("bill_into")} go={bank.accounts.length > 1} onclick={bank.accounts.length > 1 ? () => (choosing = true) : null}>{#snippet lead()}<i class="chip" style:--c={mine?.color}></i>{/snippet}</Row>
      <label class="note"><Icon name="edit" size={20} /><input bind:value={note} maxlength={phone.cfg.bills.note} placeholder={t("bank_note_hint")} disabled={busy} /></label>
    </div>
    <Keys bind:value={typed} still={busy} low={group} />
  </div>
</Page>
{#if choosing}<PickAccount title={t("bill_into")} at={into} onpick={(v) => (into = v)} onclose={() => (choosing = false)} />{/if}

<style>
  .ask {
    display: grid;
    gap: 14px;
  }
  .faces {
    display: flex;
    gap: 4px;
    margin: 0 -16px;
    padding: 2px 16px;
    overflow: auto hidden;
  }
  .faces button {
    flex: none;
    display: grid;
    justify-items: center;
    gap: 6px;
    width: 74px;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .faces .off {
    opacity: 0.45;
  }
  .faces span {
    position: relative;
  }
  .faces i {
    position: absolute;
    right: -3px;
    bottom: -2px;
    width: 22px;
    height: 22px;
    color: #fff;
    background: linear-gradient(180deg, #36bcff, #0a94ee);
    box-shadow: 0 0 0 3px var(--bg);
  }
  .faces small {
    max-width: 72px;
    font-size: 13px;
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
  .wide {
    width: 100%;
  }
</style>
