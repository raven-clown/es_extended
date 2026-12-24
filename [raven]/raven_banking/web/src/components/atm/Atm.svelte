<script>
  import Card from "../Card.svelte";
  import Head from "../Head.svelte";
  import History from "../History.svelte";
  import Icon from "../Icon.svelte";
  import Pane from "../Pane.svelte";
  import Pin from "./Pin.svelte";
  import Segmented from "../Segmented.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import { bank, chosen, money, t, want } from "../../lib/bank.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  let { close } = $props();

  const account = $derived(chosen());
  const modes = $derived(["withdraw", "deposit", "transfer", "history"].filter((name) => bank.rules[name] && (name === "history" || !account?.can || account.can[name])));
  const number = $derived(account?.number);
  const shut = $derived(account?.lock === "ask" || account?.lock === "none");
  const place = $derived(Math.max(0, bank.accounts.findIndex((entry) => entry.number === account?.number)));

  let wanted = $state("withdraw");
  const mode = $derived(modes.includes(wanted) ? wanted : (modes[0] ?? null));

  $effect(() => {
    if (mode === "history" && !shut) want(number);
  });

  function turn(by) {
    const count = bank.accounts.length;
    bank.chosen = bank.accounts[(place + by + count) % count].number;
  }
</script>

<div class="frame">
  <Head icon="atm" title={bank.title} {close}>{t("cash")} <b><SubtleNumber value={bank.cash} format={money} /></b></Head>
  <div class="card">
    {#key account?.number}<div in:dissolve><Card {account} room={bank.accounts.length > 1 ? 104 : 0} /></div>{/key}
    {#if bank.accounts.length > 1}
      <div class="turn">
        <button type="button" onclick={() => turn(-1)} aria-label={t("last_account")}><Icon name="left" size={15} /></button>
        <span>{place + 1} / {bank.accounts.length}</span>
        <button type="button" onclick={() => turn(1)} aria-label={t("next_account")}><Icon name="right" size={15} /></button>
      </div>
    {/if}
  </div>
  <section class="pane">
    {#if shut}
      {#key account.number}<Pin {account} />{/key}
    {:else}
    <Segmented items={modes.map((name) => ({ name, label: t(name), icon: name }))} value={mode} onchange={(name) => (wanted = name)} />
    {#if mode === "history"}
      <History book={bank.history[account?.number]} number={account?.number} />
    {:else if mode}
      <Pane {mode} {account} brief />
    {/if}
    {/if}
  </section>
</div>

<style>
  .frame {
    width: calc(432 * var(--u));
  }
  .card {
    position: relative;
  }
  .pane {
    height: calc(516 * var(--u));
  }
  .turn {
    position: absolute;
    right: calc(9 * var(--u));
    top: calc(9 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: calc(2 * var(--u));
    border-radius: calc(9 * var(--u));
    background: rgba(5, 8, 14, 0.32);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: rgba(255, 255, 255, 0.82);
  }
  .turn button {
    width: calc(28 * var(--u));
    height: calc(26 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: calc(7 * var(--u));
    background: transparent;
    color: inherit;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .turn button:hover {
    background: rgba(255, 255, 255, 0.14);
  }
</style>
