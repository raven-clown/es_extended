<script>
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Segmented from "../Segmented.svelte";
  import { admin, run } from "../../lib/admin.svelte.js";
  import { readNumber } from "../../lib/field.js";
  import { fill, num, when } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { debt, edited, extras, payable, titleOf } from "../../lib/rules.js";
  import { more } from "../../lib/scroll.js";
  import { money, t, ui } from "../../lib/ui.svelte.js";

  let { record } = $props();

  const page = ui.page;
  const rules = page.rules;
  const now = Math.floor(Date.now() / 1000);
  const words = { today: t("today"), yesterday: t("yesterday") };
  const ROW = 40;
  const FOR_BILL = [rules.edit && { name: "change", label: t("change") }, rules.cancel && { name: "cancel", label: t("cancel") }].filter(Boolean);
  const FOR_PERSON = [rules.write && { name: "write", label: t("new_bill") }, rules.clear && { name: "clear", label: t("clear") }].filter(Boolean);
  const FAILS = { same: "same_price", over: "bill_is_over", turns: "bill_turns" };
  const senders = [{ index: 0, label: t("admin") }, ...page.agencies];

  let picked = $state({ bill: FOR_BILL[0]?.name, person: FOR_PERSON[0]?.name });
  let agency = $state(0);
  let amount = $state(0);
  let reason = $state("");
  let said = $state(null);
  let hush = 0;
  let before = null;

  const bill = $derived([...record.open, ...record.over].find((row) => row.id === admin.bill) ?? null);
  const kind = $derived(bill ? "bill" : "person");
  const tabs = $derived(bill ? FOR_BILL : FOR_PERSON);
  const mode = $derived(picked[kind]);
  const spot = $derived(bill ? `bill ${bill.id}` : `${record.person.identifier} ${mode}`);
  const priced = $derived(mode === "write" || mode === "change");
  const sum = $derived(debt(record.open));
  const count = $derived(record.open.filter((row) => payable(row) || row.state === "asked").length);
  const plan = $derived(
    bill ? edited(bill, mode, amount, ui.page.most)
    : mode === "clear" ? { back: 0, why: count ? null : "none" }
    : { back: 0, why: amount < 1 ? "empty" : amount > page.most ? "most" : null },
  );
  const extra = $derived(bill ? extras(bill) : null);
  const note = $derived(
    said ? { ...said, key: said.text }
    : FAILS[plan.why] ? { text: t(FAILS[plan.why]), key: plan.why }
    : plan.why === "less" ? { text: fill(t("only_less"), money(bill.amount)), key: "less", bad: true }
    : plan.why === "none" ? { text: t("clear_none"), key: "none" }
    : !plan.why && plan.back > 0 ? { text: fill(t("goes_back"), money(plan.back)), key: "back" }
    : null,
  );
  const ready = $derived(!!mode && !plan.why && reason.trim().length > 0 && !admin.busy);

  // Somebody else or another bill starts empty
  $effect.pre(() => {
    const next = `${record.person.identifier} ${bill?.id ?? ""}`;
    if (next === before) return;
    before = next;
    amount = 0;
    reason = "";
  });

  function tell(text, bad = false) {
    clearTimeout(hush);
    said = { text, bad };
    hush = setTimeout(() => (said = null), 5000);
  }

  async function go() {
    if (!ready) return;
    const id = bill?.id;
    const identifier = record.person.identifier;
    const did = mode;
    const text = reason.trim();
    const answer =
      did === "write" ? await run("staffWrite", { identifier, amount, reason: text, agency: agency || undefined })
      : did === "clear" ? await run("staffClear", { identifier, reason: text })
      : did === "change" ? await run("staffEdit", { id, amount, reason: text })
      : await run("staffCancel", { id, reason: text });
    if (!answer.ok) return tell(answer.text ?? "", !answer.waits);
    amount = 0;
    reason = "";
    tell(fill(t(`did_${did}`), did === "write" ? answer.value : did === "clear" ? money(answer.value) : id));
  }
</script>

<div class="spot">
  {#key spot}
    <div class="layer" class:tall={!mode} in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>
      {#if bill}
        <div class="head"><h2 class="cut">{titleOf(bill)}</h2><strong>{money(bill.amount)}</strong></div>
        <div class="facts fade" use:more>
          <p>{[bill.sender !== titleOf(bill) && bill.sender, fill(t("no"), bill.id), when(bill.at, now, ui.months, words), bill.who, bill.where].filter(Boolean).join(", ")}</p>
          {#if bill.by || bill.why}<blockquote>{#if bill.by}<b>{fill(t(bill.state === "cancelled" ? "cancelled_by" : "changed_by"), bill.by)}</b>{/if}{bill.why ?? ""}</blockquote>{/if}
          <dl>
            {#each bill.lines as line, i (i)}<div><dt>{line.label}</dt><dd>{money(line.amount)}</dd></div>{/each}
            {#if extra.late > 0}<div><dt>{t("late")}</dt><dd>{money(extra.late)}</dd></div>{/if}
            {#if extra.more > 0}<div><dt>{t("raised")}</dt><dd>{money(extra.more)}</dd></div>{/if}
            {#if extra.off > 0}<div><dt>{t("lowered")}</dt><dd>-{money(extra.off)}</dd></div>{/if}
            {#if bill.paid > 0}<div><dt>{t("already")}</dt><dd>{money(bill.paid)}</dd></div>{/if}
          </dl>
          {#if bill.note}<p>{t("note")}: {bill.note}</p>{/if}
          {#if bill.fight}<p>{t(`fight_${bill.fight}`)}</p>{/if}
        </div>
      {:else if mode === "clear"}
        <div class="head"><h2>{t("clear")}</h2><strong>{money(sum)}</strong></div>
        <p class="long">{fill(t("clear_sum"), money(sum))}</p>
      {:else if mode === "write"}
        <div class="head"><h2>{t("from_who")}</h2></div>
        <div class="facts wide fade" use:more>
          <div class="senders" role="radiogroup" aria-label={t("from_who")}>
            <span class="mark" style="transform:translateY(calc({senders.findIndex((row) => row.index === agency) * ROW} * var(--u)))"></span>
            {#each senders as row (row.index)}
              <button type="button" role="radio" aria-checked={row.index === agency} onclick={() => (agency = row.index)}><span class="cut">{row.label}</span><Icon name="check" size={17} /></button>
            {/each}
          </div>
        </div>
      {:else}
        <Empty icon="bill" title={t("staff_pick")} />
      {/if}
    </div>
  {/key}
</div>

<div class="form" class:gone={!mode} inert={!mode}>
  <div class="tabs">
    {#key kind}
      <div in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}><Segmented items={tabs} value={mode} onchange={(name) => (picked[kind] = name)} /></div>
    {/key}
  </div>
  <label class="amount" class:off={!priced} class:bad={plan.why === "less" || plan.why === "most"}>
    <span>{t(kind === "bill" ? "new_amount" : "amount")}</span>
    <b><i>{ui.currency}</i><span class="fit"><u>{amount ? num(amount) : "0"}</u><input inputmode="numeric" maxlength="12" placeholder="0" tabindex={priced ? 0 : -1} aria-label={t("amount")} value={amount ? num(amount) : ""} oninput={(e) => (amount = readNumber(e.currentTarget))} onkeydown={(e) => e.key === "Enter" && go()} /></span></b>
  </label>
  <div class="field">
    <textarea bind:value={reason} maxlength={ui.letters} placeholder={t("staff_reason")} aria-label={t("staff_reason")}></textarea>
    <span>{reason.length} / {ui.letters}</span>
  </div>
  <p class="note" role="status">
    {#key note?.key}<span class:bad={note?.bad} in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>{note?.text ?? ""}</span>{/key}
  </p>
  <button type="button" class="act go" disabled={!ready} onclick={go}>
    {#key mode}<span in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>{mode ? t(`go_${mode}`) : ""}</span>{/key}
  </button>
</div>

<style>
  .spot {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
  }
  .layer {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding: 0 calc(18 * var(--u));
  }
  .layer.tall {
    bottom: calc(-291 * var(--u));
  }
  .head {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    height: calc(58 * var(--u));
  }
  h2 {
    min-width: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  strong {
    flex-shrink: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
  }
  .facts {
    flex: 1 1 0;
    min-height: 0;
    padding-bottom: calc(10 * var(--u));
    overflow-y: auto;
  }
  p {
    margin: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
    overflow-wrap: anywhere;
  }
  .long {
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  dl {
    margin: calc(8 * var(--u)) 0;
    font-size: calc(13.5 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    line-height: calc(24 * var(--u));
  }
  dt {
    color: var(--text-2);
    overflow-wrap: anywhere;
  }
  dd {
    flex-shrink: 0;
    margin: 0;
    font-family: var(--font-head);
    font-weight: 500;
  }
  blockquote {
    margin: calc(8 * var(--u)) 0 0;
    padding: calc(9 * var(--u)) calc(12 * var(--u));
    border-radius: calc(4 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
    background: var(--accent-soft);
    font-size: calc(13 * var(--u));
    line-height: 1.55;
    overflow-wrap: anywhere;
  }
  blockquote b {
    display: block;
    font-weight: 600;
  }
  .facts.wide {
    margin: 0 calc(-10 * var(--u));
    padding: calc(1 * var(--u)) calc(1 * var(--u)) calc(10 * var(--u));
  }
  .senders {
    position: relative;
  }
  .mark {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: calc(40 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    transition: transform var(--dur) var(--ease);
  }
  .senders button {
    position: relative;
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(10 * var(--u));
    height: calc(40 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: transparent;
    color: var(--text-2);
    font-family: var(--font-body);
    font-size: calc(14 * var(--u));
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .senders button:hover {
    background-color: rgba(255, 255, 255, 0.045);
  }
  .senders button :global(svg) {
    color: var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .senders button[aria-checked="true"] {
    color: var(--text);
  }
  .senders button[aria-checked="true"] :global(svg) {
    opacity: 1;
  }
  .form {
    flex-shrink: 0;
    margin: 0 calc(18 * var(--u)) calc(16 * var(--u));
    padding-top: calc(14 * var(--u));
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
    transition: opacity var(--dur) var(--ease);
  }
  .form.gone {
    opacity: 0;
    pointer-events: none;
  }
  .tabs {
    display: grid;
    height: calc(40 * var(--u));
  }
  .tabs > div {
    grid-area: 1 / 1;
  }
  .tabs :global(.t-tabs) {
    width: 100%;
  }
  .amount {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(50 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
    cursor: text;
    transition: opacity var(--dur) var(--ease);
  }
  .amount.off {
    opacity: 0.28;
    pointer-events: none;
  }
  .amount b {
    display: flex;
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
    color: var(--text);
    transition: color var(--dur-fast) var(--ease);
  }
  .amount.bad b {
    color: #ff9c9c;
  }
  .amount i {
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
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
  textarea {
    height: calc(76 * var(--u));
  }
  .note {
    display: grid;
    align-items: center;
    height: calc(48 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.35;
    color: var(--text-2);
  }
  .note span {
    grid-area: 1 / 1;
  }
  .note .bad {
    color: #ff9c9c;
  }
  .act {
    width: 100%;
    display: grid;
    height: calc(46 * var(--u));
    font-size: calc(14.5 * var(--u));
  }
  .act span {
    grid-area: 1 / 1;
  }
  @media (prefers-reduced-motion: reduce) {
    .mark,
    .form,
    .amount,
    .senders button :global(svg) {
      transition: none;
    }
  }
</style>
