<script>
  import { untrack } from "svelte";
  import Paper from "./Paper.svelte";
  import { argueLeft, money, send, t, ui } from "../lib/ui.svelte.js";
  import { countdown, fill } from "../lib/format.js";
  import { titleOf } from "../lib/rules.js";

  let { what, done, close } = $props();

  let paper = $state();
  let leaving = $state(false);
  let text = $state("");
  let error = $state("");
  let field = $state();

  let bill = $state(untrack(() => what.bill));
  $effect.pre(() => {
    const next = what.bill;
    untrack(() => {
      if (!leaving) return;
      if (next.id !== bill.id) text = "";
      bill = next;
      error = "";
      paper.reopen();
    });
  });

  const left = $derived(argueLeft(bill));
  const ready = $derived(text.trim() !== "" && left > 0);

  export function shut() {
    paper?.shut();
  }

  async function run() {
    if (!ready || ui.busy || leaving) return;
    error = "";
    const answer = await send("dispute", { id: bill.id, text: text.trim() });
    if (answer.ok) {
      done(bill);
      shut();
    } else error = answer.text ?? "";
  }
</script>

<Paper bind:this={paper} bind:leaving label={t("dispute_title")} title={t("dispute_title")} aside={fill(t("no"), bill.id)} hint={error || fill(t("dispute_until"), countdown(left, t("long_left")))} calm={!error} first={() => field} over={close}>
  <dl><div><dt class="cut">{titleOf(bill)}</dt><dd>{money(bill.amount)}</dd></div></dl>
  <div class="field">
    <textarea bind:this={field} bind:value={text} maxlength={ui.letters} placeholder={t("dispute_hint")} aria-label={t("dispute_title")} oninput={() => (error = "")}></textarea>
    <span>{text.length} / {ui.letters}</span>
  </div>
  {#snippet buttons()}
    <button type="button" class="act" onclick={shut}>{t("back")}</button>
    <button type="button" class="act go" disabled={!ready || ui.busy} onclick={run}>{t("dispute_send")}</button>
  {/snippet}
</Paper>

<style>
  .field {
    margin-top: calc(12 * var(--u));
  }
  textarea {
    height: calc(150 * var(--u));
  }
</style>
