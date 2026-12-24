<script>
  import Head from "../Head.svelte";
  import History from "../History.svelte";
  import Pane from "../Pane.svelte";
  import Segmented from "../Segmented.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Overview from "./Overview.svelte";
  import Wallet from "./Wallet.svelte";
  import { bank, chosen, money, t, want } from "../../lib/bank.svelte.js";

  let { close } = $props();

  const moves = $derived(["deposit", "withdraw", "transfer"].filter((name) => bank.rules[name]));
  const account = $derived(chosen());
  const number = $derived(account?.number);
  const book = $derived(bank.history[account?.number]);
  const graph = $derived(bank.rules.history && !(book?.ready && !book.count));

  let wanted = $state("deposit");
  const forms = $derived([...moves, bank.rules.settings && "settings", bank.kinds.length && "create"].filter(Boolean));
  const mode = $derived(forms.includes(wanted) ? wanted : (forms[0] ?? null));
  const columns = $derived([302, bank.rules.history && 520, mode && 348].filter(Boolean).map((wide) => `calc(${wide} * var(--u))`).join(" "));

  $effect(() => {
    want(number);
  });

  function choose(number) {
    bank.chosen = number;
    if (!moves.includes(wanted)) wanted = moves[0];
  }
</script>

<div class="frame">
  <Head icon="bank" title={bank.title} {close}>{t("cash")} <b><SubtleNumber value={bank.cash} format={money} /></b></Head>
  <div class="body" style="grid-template-columns:{columns}">
    <Wallet {choose} creating={mode === "create"} create={() => (wanted = "create")} edit={() => (wanted = "settings")} />
    {#if bank.rules.history}
      <div class="middle" class:whole={!graph}>
        {#if graph}<Overview {book} {account} />{/if}
        <section class="pane">
          <div class="head"><h2>{t("history")}</h2></div>
          <History {book} number={account?.number} />
        </section>
      </div>
    {/if}
    {#if mode}
      <section class="pane">
        {#if moves.includes(mode)}
          <Segmented items={moves.map((name) => ({ name, label: t(name), icon: name }))} value={mode} onchange={(name) => (wanted = name)} />
        {/if}
        <Pane {mode} {account} leave={moves.length ? () => (wanted = moves[0]) : null} />
      </section>
    {/if}
  </div>
</div>

<style>
  .body {
    height: calc(676 * var(--u));
    display: grid;
    grid-template-rows: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .middle {
    min-width: 0;
    display: grid;
    grid-template-rows: calc(362 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .middle.whole {
    grid-template-rows: minmax(0, 1fr);
  }
</style>
