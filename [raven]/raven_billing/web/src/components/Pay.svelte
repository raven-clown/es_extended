<script>
  import { tick, untrack } from "svelte";
  import { money, send, t, ui } from "../lib/ui.svelte.js";
  import { digits, fill, num } from "../lib/format.js";
  import { owed, payment, sources, titleOf } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { what, bills, done, close } = $props();

  let open = $state(false);
  let leaving = $state(false);
  let typed = $state(null);
  let from = $state(null);
  let error = $state("");
  let stuck = $state(false);
  let field = $state();
  let confirm = $state();

  let going = 0;
  // Opened again while it was still closing
  $effect.pre(() => {
    void what;
    untrack(() => {
      if (!leaving) return;
      clearTimeout(going);
      leaving = stuck = false;
      typed = from = null;
      error = "";
      open = true;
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
  const places = $derived(sources(ui, { cash: t("cash"), bank: t("bank"), any: (first, second) => fill(t("any"), first, second) }));
  const chosen = $derived(ui.rules.choose ? (places.find((place) => place.from === from) ?? places[0]) : { from: null, have: ui.cash + ui.bank });
  const plan = $derived(payment({ need, have: chosen.have, typed, part }));
  const lines = $derived(
    what.all
      ? shown.map((bill) => ({ id: bill.id, label: titleOf(bill), amount: owed(bill) }))
      : (shown[0]?.lines ?? []).map((line, i) => ({ id: i, label: line.label, amount: line.amount })),
  );
  const before = $derived(what.all ? 0 : (shown[0]?.amount ?? 0) - need);
  const hint = $derived(error || (plan.why === "poor" ? t("poor") : plan.why === "over" ? fill(t("most"), money(need)) : ""));

  $effect(() => {
    tick().then(() => {
      void confirm?.offsetWidth;
      open = true;
      (part ? field : confirm)?.focus({ preventScroll: true });
    });
  });

  export function shut() {
    if (leaving) return;
    leaving = true;
    open = false;
    going = setTimeout(close, 150);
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

  function type(e) {
    const node = e.currentTarget;
    const after = node.value.slice(node.selectionEnd).replace(/\D/g, "").length;
    const plain = digits(node.value);
    typed = Number(plain) || 0;
    error = "";
    const text = plain ? num(plain) : "";
    node.value = text;
    let place = text.length;
    for (let left = after; left > 0 && place > 0; place -= 1) if (/\d/.test(text[place - 1])) left -= 1;
    node.setSelectionRange(place, place);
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

<div class="over t-scrim" class:is-open={open} class:is-closing={leaving} role="presentation" onclick={(e) => e.target === e.currentTarget && shut()}>
  <div class="slip t-modal" class:is-open={open} class:is-closing={leaving} role="dialog" aria-modal="true" aria-label={t("pay")}>
    <div class="paper">
      <div class="title">
        <h2 class="cut">{what.all ? t("all_title") : shown[0]?.sender}</h2>
        <span>{what.all ? "" : fill(t("no"), what.id)}</span>
      </div>
      <dl class="fade" use:more>
        {#each lines as line (line.id)}<div><dt class="cut">{line.label}</dt><dd>{money(line.amount)}</dd></div>{/each}
        {#if before > 0}<div class="minus"><dt>{t("already")}</dt><dd>-{money(before)}</dd></div>{/if}
      </dl>
      <hr />
      <label class="amount" class:bad={plan.why === "over" || plan.why === "poor"} class:fixed={!part}>
        <span>{t("amount")}</span>
        <b>
          <i>{ui.currency}</i>
          {#if part}
            <span class="fit"><u>{plan.amount ? num(plan.amount) : "0"}</u><input bind:this={field} inputmode="numeric" maxlength="12" placeholder="0" aria-label={t("amount")} value={plan.amount ? num(plan.amount) : ""} oninput={type} onkeydown={(e) => e.key === "Enter" && run()} /></span>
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
        <div class="places fade" role="radiogroup" aria-label={t("source")} use:more>
          {#each places as place (place.from)}
            <button type="button" role="radio" aria-checked={place === chosen} onclick={() => choose(place)}>
              <span class="dot"></span><span class="name cut">{place.name}</span><b>{money(place.have)}</b>
            </button>
          {/each}
        </div>
      {/if}
      <p class="hint" class:waits={stuck} class:in={hint} role="status">{hint}</p>
    </div>
    <div class="buttons">
      <button type="button" class="act" onclick={shut}>{t("back")}</button>
      <button type="button" class="act go" bind:this={confirm} disabled={!!plan.why || ui.busy || stuck} onclick={run}>{fill(t("confirm"), money(plan.amount))}</button>
    </div>
  </div>
</div>

<style>
  .over {
    position: absolute;
    inset: 0;
    z-index: 5;
    display: grid;
    place-items: center;
    border-radius: inherit;
    background: rgba(5, 8, 14, 0.74);
  }
  .over.is-closing {
    pointer-events: none;
  }
  .slip {
    width: calc(400 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .paper {
    --cut: calc(9 * var(--u));
    display: flex;
    flex-direction: column;
    padding: calc(20 * var(--u)) calc(22 * var(--u)) calc(18 * var(--u));
    border-radius: calc(14 * var(--u)) calc(14 * var(--u)) 0 0;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.075), rgba(255, 255, 255, 0) 40%), #171d2a;
    -webkit-mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
    mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
  }
  .title {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .title span {
    flex-shrink: 0;
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    line-height: 1.5;
    color: var(--text);
  }
  dl {
    flex-shrink: 0;
    max-height: calc(132 * var(--u));
    margin: calc(6 * var(--u)) 0 0;
    overflow-y: auto;
    font-size: calc(13.5 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    line-height: calc(26 * var(--u));
  }
  dt {
    color: var(--text-2);
  }
  dd {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 500;
  }
  .minus dt,
  .minus dd {
    color: var(--money);
  }
  hr {
    width: 100%;
    margin: calc(12 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
  }
  .amount {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(58 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
    cursor: text;
  }
  .amount.fixed {
    cursor: default;
  }
  .amount b {
    display: flex;
    font-family: var(--font-head);
    font-size: calc(32 * var(--u));
    font-weight: 600;
    letter-spacing: -0.015em;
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
  h4 {
    margin: calc(14 * var(--u)) 0 calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--muted);
  }
  .places {
    max-height: calc(200 * var(--u));
    margin: 0 calc(-10 * var(--u));
    overflow-y: auto;
  }
  .places button {
    width: 100%;
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(40 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: transparent;
    color: var(--text-2);
    font-size: calc(13.5 * var(--u));
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .places button:hover {
    background-color: rgba(255, 255, 255, 0.05);
  }
  .places button[aria-checked="true"] {
    background-color: rgba(255, 255, 255, 0.075);
    color: var(--text);
  }
  .name {
    flex: 1 1 0;
    min-width: 0;
  }
  .places b {
    font-family: var(--font-head);
    font-weight: 600;
  }
  .dot {
    position: relative;
    flex-shrink: 0;
    width: calc(16 * var(--u));
    height: calc(16 * var(--u));
    border-radius: 50%;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--faint);
  }
  .dot::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: 50%;
    background: radial-gradient(circle, #061420 0 calc(2.6 * var(--u)), var(--accent) calc(3.2 * var(--u)));
    opacity: 0;
    transform: scale(0.6);
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  [aria-checked="true"] .dot::after {
    opacity: 1;
    transform: scale(1);
  }
  .hint {
    display: grid;
    align-items: center;
    height: calc(42 * var(--u));
    margin: calc(6 * var(--u)) 0 0;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: #ff9c9c;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .hint.in {
    opacity: 1;
  }
  .hint.waits {
    color: var(--text-2);
  }
  .buttons {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    gap: calc(10 * var(--u));
  }
  .buttons .act {
    height: calc(46 * var(--u));
    font-size: calc(14.5 * var(--u));
  }
  .buttons .act:not(.go),
  .buttons .act:disabled {
    background-color: #1d2433;
  }
  @media (prefers-reduced-motion: reduce) {
    .hint,
    .dot::after {
      transition: none;
    }
  }
</style>
