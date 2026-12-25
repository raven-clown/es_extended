<script>
  import Empty from "./Empty.svelte";
  import Face from "./Face.svelte";
  import Icon from "./Icon.svelte";
  import Segmented from "./Segmented.svelte";
  import { money, send, t, ui } from "../lib/ui.svelte.js";
  import { readNumber } from "../lib/field.js";
  import { fill, num, when } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";
  import { caseAt, judged } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { page } = $props();

  const VERDICTS = ["keep", "lower", "cancel"];
  const verdicts = VERDICTS.map((name) => ({ name, label: t(name) }));
  const now = Math.floor(Date.now() / 1000);
  const names = { today: t("today"), yesterday: t("yesterday") };

  let over = $state([]);
  let id = $state(null);
  let before = 0;
  let answered = null;
  let verdict = $state(null);
  let amount = $state(0);
  let text = $state("");
  let said = $state(null);
  let field = $state();
  let hush = 0;

  const cases = $derived(page.disputes.filter((entry) => !over.includes(entry.id)));
  const at = $derived(caseAt(cases, id, before));
  const entry = $derived(cases[at]);
  const plan = $derived(judged(entry, verdict, amount));
  const locked = $derived(!entry ? "" : !page.judge ? t("not_judge") : entry.mine ? t("mine") : entry.passed ? t("passed") : "");
  const note = $derived(
    said ? { ...said, key: said.text }
    : locked ? { text: locked, key: locked }
    : verdict === "lower" && plan.why === "over" ? { text: fill(t("judge_less"), money(entry.amount)), key: "over", bad: true }
    : verdict && !plan.why && plan.back > 0 ? { text: fill(t("goes_back"), money(plan.back)), key: "back" }
    : null,
  );

  // Another case starts without the answer of the last one
  $effect.pre(() => {
    const next = entry?.id ?? null;
    before = at;
    id = next;
    if (next === answered) return;
    answered = next;
    verdict = null;
    amount = 0;
    text = "";
  });

  function tell(line, bad = false) {
    clearTimeout(hush);
    said = { text: line, bad };
    hush = setTimeout(() => (said = null), 5000);
  }

  function choose(name) {
    verdict = name;
    if (name === "lower") field?.focus({ preventScroll: true });
  }

  async function decide() {
    if (!entry || locked || plan.why || ui.busy) return;
    const now = entry;
    const answer = await send("judge", { id: now.id, verdict: VERDICTS.indexOf(verdict) + 1, amount: verdict === "lower" ? amount : undefined, text: text.trim() });
    if (answer.ok) {
      over = [...over, now.id];
      tell(fill(t("decided"), now.id));
    } else tell(answer.text ?? "", true);
  }
</script>

<div class="head">
  <h2>{t("tab_disputes")}</h2>
  <div class="turn" class:gone={cases.length < 2}>
    <button type="button" aria-label="-" disabled={at === 0 || cases.length < 2} onclick={() => (id = cases[at - 1].id)}><Icon name="left" size={17} /></button>
    <span>{fill(t("one_of"), at + 1, cases.length)}</span>
    <button type="button" aria-label="+" disabled={at >= cases.length - 1} onclick={() => (id = cases[at + 1].id)}><Icon name="right" size={17} /></button>
  </div>
</div>

<div class="spot">
  {#key entry?.id}
    <div class="case" in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>
      {#if entry}
        <div class="who">
          <Face name={entry.name} size={40} />
          <span><b class="cut">{entry.name}</b><em class="cut">{fill(t("no"), entry.id)}, {when(entry.at, now, ui.months, names)}</em></span>
          <strong>{money(entry.amount)}</strong>
        </div>
        <div class="facts fade" use:more>
          <blockquote>{entry.text}</blockquote>
          <dl>
            {#each entry.lines as line, i (i)}<div><dt class="cut">{line.label}</dt><dd>{money(line.amount)}</dd></div>{/each}
          </dl>
          <p>{[fill(t("written_by"), entry.who), entry.where, entry.paid > 0 && fill(t("paid_so_far"), money(entry.paid))].filter(Boolean).join(", ")}</p>
          {#if entry.note}<p>{t("note")}: {entry.note}</p>{/if}
        </div>
      {/if}
    </div>
  {/key}
</div>
<div class="none" class:gone={entry}><Empty title={t("no_disputes")} hint={t("no_disputes_hint")} /></div>

<div class="judge" class:gone={!entry} class:locked inert={!entry || !!locked}>
  <Segmented items={verdicts} value={verdict} onchange={choose} />
  <label class="amount" class:off={verdict !== "lower"} class:bad={verdict === "lower" && plan.why === "over"}>
    <span>{t("new_amount")}</span>
    <b><i>{ui.currency}</i><span class="fit"><u>{amount ? num(amount) : "0"}</u><input bind:this={field} inputmode="numeric" maxlength="12" placeholder="0" tabindex={verdict === "lower" ? 0 : -1} aria-label={t("new_amount")} value={amount ? num(amount) : ""} oninput={(e) => (amount = readNumber(e.currentTarget))} onkeydown={(e) => e.key === "Enter" && decide()} /></span></b>
  </label>
  <div class="field">
    <textarea bind:value={text} maxlength={ui.letters} placeholder={t("verdict_hint")} aria-label={t("verdict_hint")}></textarea>
    <span>{text.length} / {ui.letters}</span>
  </div>
</div>
<p class="note" role="status">
  {#key note?.key}<span class:bad={note?.bad} in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>{note?.text ?? ""}</span>{/key}
</p>
<button type="button" class="act go" class:gone={!entry} disabled={!entry || !!locked || !!plan.why || ui.busy} onclick={decide}>{t("decide")}</button>

<style>
  .head {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(64 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(20 * var(--u));
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  .turn {
    display: flex;
    align-items: center;
    font-size: calc(13 * var(--u));
    color: var(--text-2);
    transition: opacity var(--dur) var(--ease);
  }
  .turn button {
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: calc(8 * var(--u));
    background: transparent;
    color: var(--text-2);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .turn button:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.08);
    color: var(--text);
  }
  .turn button:disabled {
    color: var(--faint);
    cursor: default;
  }
  .turn span {
    padding: 0 calc(4 * var(--u));
  }
  .gone {
    opacity: 0 !important;
    pointer-events: none;
  }
  .none {
    position: absolute;
    inset: calc(64 * var(--u)) 0 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .judge :global(.t-tabs) {
    width: 100%;
  }
  .spot {
    flex: 1 1 0;
    min-height: 0;
    display: grid;
    grid-template: minmax(0, 1fr) / minmax(0, 1fr);
    padding: 0 calc(20 * var(--u));
  }
  .case {
    grid-area: 1 / 1;
    display: flex;
    flex-direction: column;
  }
  .who {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .who span {
    flex: 1 1 0;
    min-width: 0;
  }
  .who :global(.face) {
    flex: 0 0 auto;
  }
  .who b,
  .who em {
    display: block;
    line-height: 1.5;
  }
  .who b {
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  .who em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
  }
  .facts {
    flex: 1 1 0;
    min-height: 0;
    margin-top: calc(12 * var(--u));
    padding-bottom: calc(8 * var(--u));
    overflow-y: auto;
  }
  blockquote {
    margin: 0;
    padding: calc(11 * var(--u)) calc(14 * var(--u));
    border-radius: calc(4 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
    background: var(--accent-soft);
    font-size: calc(14 * var(--u));
    line-height: 1.55;
    overflow-wrap: anywhere;
  }
  dl {
    margin: calc(10 * var(--u)) 0 calc(6 * var(--u));
    font-size: calc(13.5 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    line-height: calc(25 * var(--u));
  }
  dt {
    color: var(--text-2);
  }
  dd {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 500;
  }
  .facts p {
    margin: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
    overflow-wrap: anywhere;
  }
  .judge {
    flex-shrink: 0;
    margin: 0 calc(20 * var(--u));
    padding-top: calc(14 * var(--u));
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
    transition: opacity var(--dur) var(--ease);
  }
  .judge.locked {
    opacity: 0.4;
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
    height: calc(92 * var(--u));
  }
  .note {
    flex-shrink: 0;
    display: grid;
    align-items: center;
    height: calc(38 * var(--u));
    margin: 0 calc(20 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.4;
    color: var(--text-2);
  }
  .note span {
    grid-area: 1 / 1;
  }
  .note .bad {
    color: #ff9c9c;
  }
  .act {
    flex-shrink: 0;
    height: calc(46 * var(--u));
    margin: 0 calc(20 * var(--u)) calc(18 * var(--u));
    font-size: calc(14.5 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .turn,
    .none,
    .judge,
    .amount {
      transition: none;
    }
  }
</style>
