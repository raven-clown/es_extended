<script>
  import Face from "../Face.svelte";
  import Head from "../Head.svelte";
  import Icon from "../Icon.svelte";
  import Pane from "../Pane.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, chosen, money, t } from "../../lib/bank.svelte.js";

  let { close } = $props();

  const account = $derived(chosen());
  const many = $derived(bank.accounts.length > 1);
  const tone = $derived(bank.colors[(account?.color ?? 1) - 1]?.hex);

  function turn(by) {
    const place = bank.accounts.findIndex((entry) => entry.number === account?.number);
    bank.chosen = bank.accounts[(place + by + bank.accounts.length) % bank.accounts.length].number;
  }

  function paid(answer, amount) {
    if (answer.pending || !bank.features.slip) return;
    bank.slip = {
      row: { at: Date.now() / 1000, kind: "transfer", label: t("paid"), amount: -(answer.amount ?? amount), fee: answer.fee, person: bank.payee.person, other: bank.payee.text, where: bank.title },
      account,
    };
  }
</script>

<div class="frame r-win r-cap">
  <Head icon="qr" title={bank.title} {close}>{t("pay_here")}</Head>
  <div class="ways">
    <div class="way">
      <Face name={account?.name} color={tone} size={38} />
      <span class="who"><em>{t("from")}</em><b>{account?.name ?? ""}</b></span>
      <span class="have">{#if account?.balance == null}{t("hidden")}{:else}{#key account.number}<SubtleNumber value={account.balance} format={money} />{/key}{/if}</span>
      {#if many}
        <span class="turn">
          <button type="button" onclick={() => turn(-1)} aria-label={t("last_account")}><Icon name="left" size={15} /></button>
          <button type="button" onclick={() => turn(1)} aria-label={t("next_account")}><Icon name="right" size={15} /></button>
        </span>
      {/if}
    </div>
    <span class="node"><Icon name="down" size={14} /></span>
    <div class="way payee">
      <Face name={bank.payee?.person} size={38} />
      <span class="who"><em>{t("to")}</em><b>{bank.payee?.person ?? ""}</b></span>
      <span class="number">{bank.payee?.text ?? ""}</span>
    </div>
  </div>
  <section class="pane" class:set={bank.payee?.amount}>
    <Pane mode="transfer" {account} brief payee={bank.payee} done={paid} />
  </section>
</div>

<style>
  .frame {
    width: calc(432 * var(--u));
  }
  .ways {
    position: relative;
    display: grid;
    gap: calc(6 * var(--u));
  }
  .way {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(64 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .payee {
    background: rgba(var(--accent-rgb), 0.18);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .node {
    position: absolute;
    left: calc(31 * var(--u));
    top: 50%;
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    margin: calc(-12 * var(--u)) 0 0 calc(-12 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--accent);
    color: #061420;
  }
  .who {
    flex: 1 1 0;
    min-width: 0;
  }
  .who em,
  .who b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  .who em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .who b {
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
  }
  .have {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    color: var(--money);
  }
  .number {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  .turn {
    display: flex;
    gap: calc(4 * var(--u));
  }
  .turn button {
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.06);
    color: var(--text-2);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .turn button:hover {
    background: rgba(255, 255, 255, 0.14);
    color: var(--text);
  }
  .pane {
    height: calc(388 * var(--u));
  }
  .pane.set {
    height: calc(284 * var(--u));
  }
</style>
