<script>
  import { untrack } from "svelte";
  import Paper from "./Paper.svelte";
  import Places from "./Places.svelte";
  import { money, places, send, t, ui } from "../lib/ui.svelte.js";
  import { readNumber } from "../lib/field.js";
  import { fill, num } from "../lib/format.js";
  import { extras, owed, payment, titleOf } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { what, bills, done, close } = $props();

  let paper = $state();
  let leaving = $state(false);
  let typed = $state(null);
  let from = $state(null);
  let error = $state("");
  let stuck = $state(false);
  let field = $state();
  let confirm = $state();

  $effect.pre(() => {
    void what;
    untrack(() => {
      if (!leaving) return;
      stuck = false;
      typed = from = null;
      error = "";
      paper.reopen();
    });
  });

  const live = $derived(what.all ? bills : bills.filter((bill) => bill.id === what.id));
  let shown = $state([]);
  $effect.pre(() => {
    if (leaving) return;
    if (live.length) shown = live;
    else shut();
  });

  const need = $derived(shown.reduce((sum, bill) => sum + owed(bill), 0));
  const part = $derived(ui.rules.part && !what.all);
  const list = $derived(places());
  const chosen = $derived(ui.rules.choose ? (list.find((place) => place.from === from) ?? list[0]) : { from: null, have: ui.cash + ui.bank });
  const plan = $derived(payment({ need, have: chosen.have, typed, part }));
  const lines = $derived(
    what.all
      ? shown.map((bill) => ({ id: bill.id, label: titleOf(bill), amount: owed(bill) }))
      : (shown[0]?.lines ?? []).map((line, i) => ({ id: i, label: line.label, amount: line.amount })),
  );
  const before = $derived(what.all ? 0 : (shown[0]?.amount ?? 0) - need);
  const extra = $derived(what.all || !shown[0] ? { late: 0, off: 0, more: 0 } : extras(shown[0]));
  const hint = $derived(error || (plan.why === "poor" ? t("poor") : plan.why === "over" ? fill(t("most"), money(need)) : ""));

  export function shut() {
    if (paper) paper.shut();
    else queueMicrotask(close);
  }

  function choose(place) {
    from = place.from;
    error = "";
  }

  function set(amount) {
    typed = amount;
    error = "";
    field?.focus({ preventScroll: true });
  }

  async function run() {
    if (plan.why || ui.busy || leaving || stuck) return;
    error = "";
    const place = ui.rules.choose ? chosen.from : null;
    const answer = what.all ? await send("payAll", { from: place }) : await send("pay", { id: what.id, amount: part ? plan.amount : undefined, from: place });
    if (answer.ok) {
      done(answer);
      shut();
    } else {
      error = answer.text ?? "";
      stuck = answer.waits === true;
    }
  }
</script>

<Paper
  bind:this={paper} bind:leaving label={t("pay")} title={what.all ? t("all_title") : shown[0]?.sender} aside={what.all ? "" : fill(t("no"), what.id)}
  {hint} calm={stuck} first={() => (part ? field : confirm)} over={close}
>
  <dl class="fade" use:more>
    {#each lines as line (line.id)}<div><dt class="cut">{line.label}</dt><dd>{money(line.amount)}</dd></div>{/each}
    {#if extra.more > 0}<div><dt>{t("raised")}</dt><dd>{money(extra.more)}</dd></div>{/if}
    {#if extra.off > 0}<div class="minus"><dt>{t("lowered")}</dt><dd>-{money(extra.off)}</dd></div>{/if}
    {#if extra.late > 0}<div><dt>{t("late")}</dt><dd>{money(extra.late)}</dd></div>{/if}
    {#if before > 0}<div class="minus"><dt>{t("already")}</dt><dd>-{money(before)}</dd></div>{/if}
  </dl>
  <hr />
  <label class="amount" class:bad={plan.why === "over" || plan.why === "poor"} class:typing={part}>
    <span>{t("amount")}</span>
    <b>
      <i>{ui.currency}</i>
      {#if part}
        <span class="fit"><u>{plan.amount ? num(plan.amount) : "0"}</u><input bind:this={field} inputmode="numeric" maxlength="12" placeholder="0" aria-label={t("amount")} value={plan.amount ? num(plan.amount) : ""} oninput={(e) => { typed = readNumber(e.currentTarget); error = ""; }} onkeydown={(e) => e.key === "Enter" && run()} /></span>
      {:else}
        <span>{num(plan.amount)}</span>
      {/if}
    </b>
  </label>
  {#if part}
    <div class="quick">
      <button type="button" class="act" onclick={() => set(Math.ceil(need / 2))}>{t("half")}</button>
      <button type="button" class="act" onclick={() => set(need)}>{t("whole")}</button>
    </div>
  {/if}
  {#if ui.rules.choose}
    <h4>{t("source")}</h4>
    <Places label={t("source")} items={list} value={chosen.key} {choose} />
  {/if}
  {#snippet buttons()}
    <button type="button" class="act" onclick={shut}>{t("back")}</button>
    <button type="button" class="act go" bind:this={confirm} disabled={!!plan.why || ui.busy || stuck} onclick={run}>{fill(t("confirm"), money(plan.amount))}</button>
  {/snippet}
</Paper>

<style>
  .minus dt,
  .minus dd {
    color: var(--money);
  }
  .typing {
    cursor: text;
  }
  i {
    font-style: normal;
  }
  .fit {
    position: relative;
    border-bottom: calc(2 * var(--u)) solid var(--accent-line);
  }
  .fit u {
    visibility: hidden;
    text-decoration: none;
  }
  .fit input {
    position: absolute;
    left: 0;
    top: 0;
    width: calc(100% + 8 * var(--u));
    height: 100%;
    padding: 0;
    border: 0;
    background: none;
    color: inherit;
    font: inherit;
    letter-spacing: inherit;
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
  .quick {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(8 * var(--u));
    margin-top: calc(8 * var(--u));
  }
  .quick .act {
    height: calc(36 * var(--u));
  }
</style>
