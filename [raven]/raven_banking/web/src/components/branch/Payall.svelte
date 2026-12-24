<script>
  import { untrack } from "svelte";
  import Amount from "../Amount.svelte";
  import Said from "../Said.svelte";
  import Segmented from "../Segmented.svelte";
  import { bank, call, money, send, t } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { payout } from "../../lib/rules.js";

  let { account, leave } = $props();

  let typed = $state("");
  let note = $state("");
  let who = $state(1);
  let staff = $state(null);
  let said = $state(null);
  let timer = 0;

  const number = $derived(account.number);
  const group = $derived(staff?.find((row) => row.who === who) ?? null);
  const sum = $derived(payout(Number(typed) || 0, group?.count ?? 0, account.balance, bank.features.payAll.most));
  const why = $derived(sum.why === "most" ? fill(t("most_once"), money(bank.features.payAll.most)) : account.frozen != null ? (account.frozen ? fill(t("frozen_why"), account.frozen) : t("frozen")) : sum.why === "no_money" ? t("no_money") : "");
  const line = $derived(said ?? (why ? { text: why, bad: true } : null));
  const ready = $derived(!bank.busy && account.frozen == null && !sum.why);

  async function count() {
    const mine = number;
    const answer = await call("staff", { number: mine });
    if (mine !== number) return;
    staff = answer?.ok && Array.isArray(answer.rows) ? answer.rows : [];
    if (!answer?.ok && answer?.text) say(answer);
  }

  $effect(() => {
    void number;
    untrack(() => {
      typed = note = "";
      staff = said = null;
      who = 1;
      count();
    });
  });

  function say(answer) {
    clearTimeout(timer);
    said = answer.text ? { text: answer.text, bad: !answer.ok, waits: answer.asked } : null;
    timer = setTimeout(() => (said = null), 6000);
  }

  async function submit(e) {
    e.preventDefault();
    if (!ready) return;
    const answer = await send("payall", { number, amount: Number(typed), who, note: note.trim() || undefined });
    if (answer.ok) typed = note = "";
    say(answer);
    count();
  }
</script>

<form onsubmit={submit} autocomplete="off" in:dissolve>
  <h2>{t("pay_all")}</h2>
  {#if staff?.length > 1}<Segmented small items={staff.map((row) => ({ name: row.who, label: row.label }))} value={who} onchange={(next) => (who = next)} />{/if}
  <Amount bind:typed label={t("pay_all_each")} bad={sum.why === "most" || sum.why === "no_money"} oninput={() => (said = null)} />
  <input class="field" maxlength={bank.noteMost} placeholder={t("note")} aria-label={t("note")} bind:value={note} />
  <dl>
    <div><dt>{group?.label ?? t("people")}</dt><dd>{fill(t("for_people"), group?.count ?? 0)}</dd></div>
    <div><dt>{t("pay_all_total")}</dt><dd>{money(sum.total)}</dd></div>
    {#if account.balance != null}<div><dt>{t("after")}</dt><dd>{money(sum.why ? account.balance : account.balance - sum.total)}</dd></div>{/if}
  </dl>
  <footer>
    <Said {line} />
    <div>
      <button type="button" class="act" onclick={leave}>{t("back")}</button>
      <button type="submit" class="act go" disabled={!ready}>{fill(t("do_pay_all"), sum.total > 0 && !sum.why ? money(sum.total) : "").trim()}</button>
    </div>
  </footer>
</form>

<style>
  form {
    flex: 1 1 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  dl {
    margin: auto calc(2 * var(--u)) 0;
    font-size: calc(13 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    line-height: 1.9;
  }
  dt {
    color: var(--muted);
  }
  dd {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 600;
  }
  footer {
    display: grid;
    gap: calc(8 * var(--u));
  }
  footer div {
    display: flex;
    gap: calc(8 * var(--u));
  }
  footer .act {
    height: calc(46 * var(--u));
  }
  .go {
    flex: 1 1 0;
    font-size: calc(15 * var(--u));
  }
</style>
