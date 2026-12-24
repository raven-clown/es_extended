<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import Paper from "./Paper.svelte";
  import Places from "./Places.svelte";
  import Segmented from "./Segmented.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { money, places, send, t, ui } from "../lib/ui.svelte.js";
  import { fill } from "../lib/format.js";
  import { instalments, splits } from "../lib/rules.js";

  let { what, bills, done, close } = $props();

  let paper = $state();
  let leaving = $state(false);
  let id = $state(0);
  let count = $state(untrack(() => Math.min(3, ui.rules.split.most)));
  let from = $state(null);
  let error = $state("");
  let stuck = $state(false);
  let confirm = $state();

  $effect.pre(() => {
    void what;
    untrack(() => {
      if (!leaving) return;
      stuck = false;
      id = 0;
      from = null;
      error = "";
      paper.reopen();
    });
  });

  const live = $derived(splits(bills, ui.rules.split, t("split_all")));
  let shown = $state([]);
  $effect.pre(() => {
    if (leaving) return;
    // A chosen bill that is paid or gone never turns into all bills
    if (live.length && !ui.plan && (!id || live.some((item) => item.key === id))) shown = live;
    else shut();
  });

  const rule = $derived(ui.rules.split);
  const debt = $derived(shown.find((item) => item.key === id) ?? shown[0] ?? { key: 0, have: 0 });
  const parts = $derived(instalments(debt.have, count));
  const list = $derived(places());
  const chosen = $derived(ui.rules.choose ? (list.find((place) => place.from === from) ?? list[0]) : { from: null, have: ui.cash + ui.bank });
  const poor = $derived(parts.first > chosen.have);
  const steps = $derived(rule.most <= 6 ? Array.from({ length: rule.most - 1 }, (_, i) => ({ name: i + 2, label: String(i + 2) })) : null);

  export function shut() {
    if (paper) paper.shut();
    else queueMicrotask(close);
  }

  async function run() {
    if (poor || ui.busy || leaving || stuck) return;
    error = "";
    const { next } = parts;
    const answer = await send("plan", { id: debt.key, count, from: ui.rules.choose ? chosen.from : null });
    if (answer.ok) {
      done(answer, next);
      shut();
    } else {
      error = answer.text ?? "";
      stuck = answer.waits === true;
    }
  }
</script>

<Paper bind:this={paper} bind:leaving label={t("split_title")} title={t("split_title")} hint={error || (poor ? t("poor") : t("split_hint"))} calm={stuck || (!error && !poor)} first={() => confirm} over={close}>
  {#if shown.length > 1}
    <div class="which"><Places label={t("split_title")} items={shown} value={debt.key} choose={(item) => { id = item.key; error = ""; }} /></div>
  {:else}
    <dl><div><dt class="cut">{shown[0]?.name}</dt><dd>{money(debt.have)}</dd></div></dl>
  {/if}
  <hr />
  <div class="count">
    <span>{t("split_count")}</span>
    {#if steps}
      <Segmented items={steps} value={count} onchange={(n) => (count = n)} small />
    {:else}
      <div class="steps">
        <button type="button" class="act" aria-label="-" disabled={count <= 2} onclick={() => (count -= 1)}><Icon name="less" size={15} /></button>
        <b><SubtleNumber value={count} /></b>
        <button type="button" class="act" aria-label="+" disabled={count >= rule.most} onclick={() => (count += 1)}><Icon name="plus" size={15} /></button>
      </div>
    {/if}
  </div>
  <div class="amount" class:bad={poor}><span>{t("split_now")}</span><b><SubtleNumber value={parts.first} format={money} /></b></div>
  <dl><div><dt>{fill(t("split_then"), count - 1, Math.round(rule.seconds / 360) / 10)}</dt><dd><SubtleNumber value={parts.next} format={money} /></dd></div></dl>
  {#if ui.rules.choose}
    <h4>{t("source")}</h4>
    <Places label={t("source")} items={list} value={chosen.key} choose={(place) => { from = place.from; error = ""; }} />
  {/if}
  {#snippet buttons()}
    <button type="button" class="act" onclick={shut}>{t("back")}</button>
    <button type="button" class="act go" bind:this={confirm} disabled={poor || ui.busy || stuck} onclick={run}>{fill(t("split_go"), money(parts.first))}</button>
  {/snippet}
</Paper>

<style>
  .which {
    --rows: 3;
    margin-top: calc(8 * var(--u));
  }
  .count {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(40 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .count :global(.t-tab) {
    width: calc(44 * var(--u));
  }
  .steps {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .steps .act {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    padding: 0;
  }
  .steps b {
    width: calc(38 * var(--u));
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    text-align: center;
    color: var(--text);
  }
</style>
