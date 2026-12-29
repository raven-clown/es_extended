<script>
  import Face from "./Face.svelte";
  import Head from "./Head.svelte";
  import Icon from "./Icon.svelte";
  import Reason from "./Reason.svelte";
  import Segmented from "./Segmented.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { money, send, t, ui } from "../lib/ui.svelte.js";
  import { clock, fill } from "../lib/format.js";
  import { dissolve, tearOff } from "../lib/motion.js";
  import { draft } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { close } = $props();

  const page = ui.page;
  const at = new Date();

  let kind = $state(page.kinds[0]?.name);
  let target = $state(null);
  let picking = $state(false);
  let picked = $state({});
  let own = $state({ on: false, text: "", amount: 0 });
  let note = $state("");
  let said = $state(null);
  let sheet = $state();
  let hush = 0;

  const terms = $derived(page.kinds.find((entry) => entry.name === kind) ?? {});
  const plan = $derived(draft(page, picked, own));
  const here = $derived(target && ui.people.some((person) => person.id === target.id));
  const person = $derived(ui.people.find((entry) => entry.id === target?.id) ?? target);
  const near = $derived([...ui.people].sort((a, b) => (ui.apart[a.id] ?? 99) - (ui.apart[b.id] ?? 99)));
  const ready = $derived(here && !plan.why && !ui.busy);
  const over = $derived(plan.why === "rank");

  $effect(() => {
    if (!target && ui.people.length === 1) target = { ...ui.people[0] };
  });

  function about(entry) {
    const apart = ui.apart[entry.id];
    const bills = entry.owes === 1 ? t("owes_one") : entry.owes > 1 ? fill(t("owes"), entry.owes) : "";
    return [apart !== undefined && fill(t("meters"), Number(apart).toFixed(1)), bills].filter(Boolean).join(", ");
  }

  function choose(entry) {
    target = { ...entry };
    picking = false;
  }

  function toggle(template) {
    if (picked[template.index] !== undefined) delete picked[template.index];
    else if (!plan.full) picked[template.index] = template.min;
  }

  function tell(text, bad = false) {
    clearTimeout(hush);
    said = { text, bad };
    hush = setTimeout(() => (said = null), bad ? 6000 : 5000);
  }

  async function write() {
    if (!ready) return;
    const answer = await send("issue", { kind: terms.index, target: target.id, lines: $state.snapshot(plan.lines), note: note.trim() });
    if (!answer.ok) return tell(answer.text ?? "", true);
    tearOff(sheet);
    document.activeElement?.blur();
    picked = {};
    own = { on: false, text: "", amount: 0 };
    note = "";
    tell(fill(t("written"), answer.id));
  }

  export function back() {
    if (!picking) return false;
    picking = false;
    return true;
  }

  function away(e) {
    if (picking && !e.target.closest?.("[data-who]")) picking = false;
  }
</script>

<svelte:window onpointerdown={away} />

<div class="frame r-win r-cap">
  <Head icon="pad" title={page.agency} {close}>{page.where ?? ""}</Head>

  <div class="block">
    <span class="under two"></span>
    <span class="under"></span>
    <section class="sheet" bind:this={sheet}>
      <div class="title">
        {#if page.kinds.length > 1}
          <Segmented items={page.kinds} value={kind} onchange={(name) => (kind = name)} />
        {:else}
          <h2>{terms.label ?? ""}</h2>
        {/if}
        <span>{at.getDate()} {ui.months[at.getMonth()] ?? at.getMonth() + 1}, {clock(at)}</span>
      </div>
      <hr />

      <h4>{t("for_who")}</h4>
      <div class="who" data-who>
        <button type="button" class="chosen" aria-expanded={picking} disabled={!ui.people.length && !picking} onclick={() => (picking = !picking)}>
          <span class="spot">{#key person?.id ?? 0}
            <span class="in" in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>
              {#if person}
                <Face name={person.name} size={40} />
                <span class="both"><b class="cut">{person.name}</b><em class="cut" class:bad={!here}>{here ? about(person) : t("gone_far")}</em></span>
              {:else}
                <span class="blank"><Icon name="person" size={20} /></span>
                <span class="both"><b class="cut">{ui.people.length ? t("choose") : t("nobody")}</b><em class="cut">{ui.people.length ? fill(t("close_by"), ui.people.length) : t("nobody_hint")}</em></span>
              {/if}
            </span>
          {/key}</span>
          <span class="turn" class:open={picking}><Icon name="down" size={18} /></span>
        </button>
        <div class="people t-dropdown" class:is-open={picking} data-origin="top-center" inert={!picking}>
          <div class="crowd fade" use:more>
            {#each near as entry (entry.id)}
              <button type="button" aria-pressed={entry.id === target?.id} onclick={() => choose(entry)}>
                <Face name={entry.name} size={32} />
                <span class="both"><b class="cut">{entry.name}</b><em class="cut">{about(entry)}</em></span>
                {#if entry.id === target?.id}<Icon name="check" size={18} />{/if}
              </button>
            {:else}
              <p>{t("nobody_hint")}</p>
            {/each}
          </div>
        </div>
      </div>
      <hr />

      <h4>{t(kind === "invoice" ? "services" : "reasons")}<span>{plan.lines.length} / {page.lines}</span></h4>
      <div class="reasons fade" use:more>
        {#each page.templates as template (template.index)}
          <Reason
            label={template.label} hint={template.min === template.max ? "" : fill(t("range"), money(template.min), money(template.max))}
            fixed={template.min === template.max} start={template.min} on={picked[template.index] !== undefined} full={plan.full}
            bad={plan.wrong.has(template.index)} amount={picked[template.index]} toggle={() => toggle(template)} change={(amount) => (picked[template.index] = amount)}
          />
        {/each}
        {#if page.custom}
          <Reason
            label={t("own_reason")} hint={t("own_hint")} on={own.on} full={plan.full} bad={plan.wrong.has(0) && own.amount > 0 && own.text !== ""} amount={own.amount}
            toggle={() => (own.on ? (own.on = false) : !plan.full && (own.on = true))} change={(amount) => (own.amount = amount)}
            most={page.reasonMost} words={own.text} say={(text) => (own.text = text)}
          />
        {/if}
      </div>
      <input class="note" maxlength={page.noteMost} placeholder={t("note_hint")} aria-label={t("note")} bind:value={note} />
      <hr />

      <div class="total" class:bad={over}><span>{t("total")}</span><strong><SubtleNumber value={plan.total} format={money} /></strong></div>
      <dl>
        <div class:bad={over}><dt>{over ? t("rank_over") : t("rank_most")}</dt><dd>{page.rankMost > 0 ? money(page.rankMost) : t("rank_free")}</dd></div>
        {#if terms.asks}
          <div><dt>{t("by_answer")}</dt><dd>{fill(t("answer_time"), terms.answer)}</dd></div>
        {:else if page.collect}
          <div><dt>{t("taken_after")}</dt><dd>{terms.minutes > 0 ? fill(t("minutes"), terms.minutes) : t("at_once")}</dd></div>
        {/if}
      </dl>
      <p class="said" class:seen={said} class:bad={said?.bad} role="status">{#if said}<Icon name={said.bad ? "alert" : "check"} size={16} /><span>{said.text}</span>{/if}</p>
      <button type="button" class="act go" disabled={!ready} onclick={write}>{plan.total > 0 ? fill(t("write"), money(plan.total)) : t("write_none")}</button>
    </section>
  </div>
</div>

<style>
  .frame {
    width: calc(500 * var(--u));
  }
  .block {
    position: relative;
    height: calc(806 * var(--u));
    padding-bottom: calc(10 * var(--u));
    border-radius: calc(14 * var(--u));
    overflow: hidden;
  }
  .under {
    position: absolute;
    inset: calc(40 * var(--u)) calc(3 * var(--u)) calc(5 * var(--u));
    border-radius: calc(14 * var(--u));
    background: var(--paper-under);
    box-shadow: inset 0 calc(-1 * var(--u)) 0 rgba(20, 28, 44, 0.3);
  }
  .under.two {
    inset: calc(40 * var(--u)) calc(6 * var(--u)) 0;
    background: #a9b2c1;
  }
  .sheet {
    --holes: calc(32 * var(--u));
    position: relative;
    height: 100%;
    display: flex;
    flex-direction: column;
    padding: calc(40 * var(--u)) calc(26 * var(--u)) calc(22 * var(--u));
    border-radius: calc(14 * var(--u));
    background: linear-gradient(170deg, var(--paper-1), var(--paper-2));
    color: var(--ink);
    -webkit-mask:
      radial-gradient(circle at 50% 50%, transparent calc(6 * var(--u)), #000 calc(6.6 * var(--u))) calc(8 * var(--u)) 0 / calc(32.200 * var(--u)) var(--holes) repeat-x,
      linear-gradient(#000, #000) 0 100% / 100% calc(100% - var(--holes) + 1px) no-repeat;
    mask:
      radial-gradient(circle at 50% 50%, transparent calc(6 * var(--u)), #000 calc(6.6 * var(--u))) calc(8 * var(--u)) 0 / calc(32.200 * var(--u)) var(--holes) repeat-x,
      linear-gradient(#000, #000) 0 100% / 100% calc(100% - var(--holes) + 1px) no-repeat;
  }
  .title {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(42 * var(--u));
    font-size: calc(13 * var(--u));
    color: var(--ink-2);
  }
  .title :global(.t-tabs) {
    width: calc(238 * var(--u));
  }
  .title :global(.r-tabs .t-tab) {
    color: var(--ink-2);
  }
  .title :global(.r-tabs .t-tab[aria-selected="true"]) {
    color: #ffffff;
  }
  .title :global(.r-tabs .t-tab::before) {
    background: var(--paper-field);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--ink-line);
  }
  .title :global(.r-tabs .t-tabs-pill) {
    background: linear-gradient(180deg, #20304a, #131c2d);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(27 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    color: var(--ink);
  }
  hr {
    flex-shrink: 0;
    width: 100%;
    margin: calc(12 * var(--u)) 0 calc(9 * var(--u));
    border: 0;
    border-top: calc(1 * var(--u)) dashed var(--ink-line);
  }
  h4 {
    flex-shrink: 0;
    display: flex;
    justify-content: space-between;
    margin: 0 0 calc(5 * var(--u));
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    line-height: 1.6;
    color: var(--ink-3);
  }
  .who {
    position: relative;
    z-index: 2;
    flex-shrink: 0;
  }
  .chosen {
    width: calc(100% + 16 * var(--u));
    display: flex;
    align-items: center;
    height: calc(54 * var(--u));
    margin: 0 calc(-8 * var(--u));
    padding: 0 calc(8 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: transparent;
    color: var(--ink);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .chosen:hover,
  .chosen[aria-expanded="true"] {
    background-color: var(--paper-field);
  }
  .spot {
    flex: 1 1 0;
    min-width: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr);
  }
  .in {
    grid-area: 1 / 1;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .both {
    flex: 1 1 0;
    min-width: 0;
  }
  .both b,
  .both em {
    display: block;
    line-height: 1.5;
  }
  .both b {
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  .both em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--ink-3);
  }
  .both em.bad,
  .bad dt,
  .bad dd {
    color: var(--ink-red);
  }
  .blank {
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--paper-field);
    color: var(--ink-3);
  }
  .turn {
    flex-shrink: 0;
    color: var(--ink-3);
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  .turn.open {
    transform: rotate(180deg);
  }
  .people {
    position: absolute;
    top: calc(100% + 6 * var(--u));
    left: calc(-8 * var(--u));
    right: calc(-8 * var(--u));
    padding: calc(6 * var(--u));
    border-radius: calc(16 * var(--u));
    background: #fbfcfe;
    box-shadow:
      0 0 0 calc(1 * var(--u)) rgba(38, 52, 78, 0.14),
      0 calc(18 * var(--u)) calc(36 * var(--u)) calc(-14 * var(--u)) rgba(20, 28, 44, 0.55);
  }
  .crowd {
    max-height: calc(284 * var(--u));
    overflow-y: auto;
  }
  .chosen:disabled {
    background: transparent;
    cursor: default;
  }
  .chosen:disabled .turn {
    opacity: 0;
  }
  .people button {
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(11 * var(--u));
    background: transparent;
    color: var(--ink);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .people button:hover {
    background-color: rgba(38, 52, 78, 0.07);
  }
  .people .both b {
    font-size: calc(14 * var(--u));
  }
  .people button > :global(svg) {
    color: var(--ink-accent);
  }
  .people p {
    margin: 0;
    padding: calc(12 * var(--u));
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--ink-3);
  }
  .reasons {
    flex: 1 1 0;
    min-height: 0;
    margin: 0 calc(-2 * var(--u));
    padding: calc(2 * var(--u));
    overflow-y: auto;
  }
  .note {
    flex-shrink: 0;
    height: calc(42 * var(--u));
    margin-top: calc(10 * var(--u));
    padding: 0 calc(17 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--paper-field);
    color: var(--ink);
    font-family: var(--font-body);
    font-size: calc(13.5 * var(--u));
    user-select: text;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .note::placeholder {
    color: var(--ink-3);
  }
  .note:focus {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .total {
    flex-shrink: 0;
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    font-size: calc(15 * var(--u));
    font-weight: 500;
  }
  .total strong {
    font-family: var(--font-head);
    font-size: calc(36 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    letter-spacing: -0.02em;
    transition: color var(--dur-fast) var(--ease);
  }
  .total.bad strong {
    color: var(--ink-red);
  }
  dl {
    flex-shrink: 0;
    height: calc(44 * var(--u));
    margin: 0;
    font-size: calc(13 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    line-height: calc(22 * var(--u));
  }
  dt {
    color: var(--ink-3);
  }
  dd {
    margin: 0;
    font-weight: 500;
    color: var(--ink);
  }
  .said {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(38 * var(--u));
    margin: calc(2 * var(--u)) 0;
    font-size: calc(13 * var(--u));
    font-weight: 500;
    line-height: 1.4;
    color: var(--ink-ok);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .said.seen {
    opacity: 1;
  }
  .said.bad {
    color: var(--ink-red);
  }
  .act {
    flex-shrink: 0;
    height: calc(48 * var(--u));
    font-size: calc(15 * var(--u));
  }
  .act:disabled {
    box-shadow: none;
    color: var(--ink-3);
    background: rgba(38, 52, 78, 0.12);
  }
  @media (prefers-reduced-motion: reduce) {
    .said,
    .turn {
      transition: none;
    }
  }
</style>
