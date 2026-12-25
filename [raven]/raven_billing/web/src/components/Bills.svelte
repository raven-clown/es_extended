<script>
  import Argue from "./Argue.svelte";
  import Bill from "./Bill.svelte";
  import Head from "./Head.svelte";
  import Icon from "./Icon.svelte";
  import Pay from "./Pay.svelte";
  import Split from "./Split.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { argueLeft, disputed, money, planLeft, readOver, send, t, ui } from "../lib/ui.svelte.js";
  import { countdown, fill, when } from "../lib/format.js";
  import { dissolve, fold, glide } from "../lib/motion.js";
  import { arranged, debt, payable, splits, titleOf } from "../lib/rules.js";
  import { more } from "../lib/scroll.js";

  let { close } = $props();

  let paying = $state(null);
  let splitting = $state(null);
  let arguing = $state(null);
  let dialogs = $state({});
  let said = $state(null);
  let hush = 0;

  let order = [];
  const rows = $derived.by(() => {
    const list = arranged(order, ui.bills);
    order = list.map((bill) => bill.id);
    return list;
  });
  const open = $derived(rows.filter(payable));
  const sum = $derived(debt(ui.bills));
  const line = $derived(open.length === 0 ? t("nothing_open") : open.length === 1 ? t("open_one") : fill(t("open_count"), open.length));
  const splittable = $derived(!ui.plan && splits(open, ui.rules.split, "").length > 0);
  const today = $derived(Math.floor(Date.now() / 1000) + 0 * ui.read);

  let list = $state();
  let before = null;
  const planned = $derived(!!ui.plan);
  $effect.pre(() => {
    void rows;
    void ui.over;
    void planned;
    before = list ? glide.places(list) : null;
  });
  $effect(() => {
    void rows;
    void ui.over;
    void planned;
    // A line that unfolds inside a bill has its first height only after this moment
    if (before) queueMicrotask(() => list && glide(list, before));
  });

  function tell(text, bad = false) {
    clearTimeout(hush);
    said = { text, bad, id: performance.now() };
    hush = setTimeout(() => (said = null), 4500);
  }

  function done(answer) {
    tell(fill(t("done"), money(answer.amount)));
  }

  function parted(result, next) {
    tell(fill(t("split_done"), money(result.amount), money(next)));
  }

  function argued(bill) {
    disputed(bill.id);
    tell(t("dispute_sent"));
  }

  async function answer(bill, yes) {
    const result = await send(yes ? "accept" : "decline", { id: bill.id });
    if (result.ok) tell(t(yes ? "accepted" : "declined"));
    else if (result.text) tell(result.text, true);
  }

  const stateOf = (bill) => (bill.fight === "open" ? t("fight_open") : bill.state === "paid" ? t(bill.auto ? "state_auto" : "state_paid") : t(`state_${bill.state}`));

  export function back() {
    const top = (paying && dialogs.pay) || (splitting && dialogs.split) || (arguing && dialogs.argue);
    top?.shut();
    return !!top;
  }
</script>

<div class="frame">
  <Head icon="bill" title={t("bills")} {close}>{t("cash")} <b>{money(ui.cash)}</b>{t("bank")} <b>{money(ui.bank)}</b></Head>

  <section class="hero" class:clear={sum === 0}>
    <div class="sum">
      <span class="line">
        {#key said?.id ?? line}
          <span class:bad={said?.bad} class:good={said && !said.bad} in:dissolve={{ delay: 90 }} out:dissolve={{ duration: 90 }}>
            {#if said}<Icon name={said.bad ? "alert" : "check"} size={15} />{/if}{said?.text ?? line}
          </span>
        {/key}
      </span>
      <strong><SubtleNumber value={sum} format={money} /></strong>
    </div>
    {#if ui.rules.split}
      <button type="button" class="act split" class:away={!splittable} disabled={!splittable || ui.busy} onclick={() => (splitting = {})}>{t("split")}</button>
    {/if}
    {#if ui.rules.all}
      <button type="button" class="act go" class:away={sum === 0} disabled={sum === 0 || ui.busy} onclick={() => (paying = { all: true })}>{t("pay_all")}</button>
    {/if}
  </section>

  <section class="pane">
    <div class="list fade" bind:this={list} use:more>
      {#if ui.plan}
        <div in:dissolve out:fold>
          <div class="plan">
            <Icon name="parts" size={18} />
            <span class="cut">{fill(t("split_next"), money(ui.plan.amount), countdown(planLeft(), t("long_left")))}</span>
            <em>{fill(t("split_left"), ui.plan.left)}</em>
          </div>
        </div>
      {/if}
      {#each rows as bill (bill.id)}
        <div in:dissolve out:fold><Bill {bill} pay={() => (paying = { id: bill.id })} argue={() => (arguing = { bill })} {answer} /></div>
      {/each}
      {#if ui.over.length}
        <h2 class:first={!rows.length}>{t("over")}</h2>
        {#each ui.over as bill (bill.id)}
          <div in:dissolve class:void={bill.state !== "paid"}>
            <div class="old">
              <span class="cut">{titleOf(bill)}</span>
              <em class="cut">{when(bill.closed ?? bill.at, today, ui.months, { today: t("today"), yesterday: t("yesterday") })}, {stateOf(bill)}</em>
              {#if argueLeft(bill) > 0}<button type="button" out:dissolve={{ duration: 90 }} disabled={ui.busy} onclick={() => (arguing = { bill })}>{t("dispute")}</button>{/if}
              <b>{money(bill.amount)}</b>
            </div>
            {#if bill.verdict}<p class="verdict cut">{t(`fight_${bill.fight}`)}: {bill.verdict}</p>{/if}
          </div>
        {/each}
        {#if ui.more}<button type="button" class="act older" onclick={() => readOver(true)}>{t("more")}</button>{/if}
      {:else if !rows.length}
        <div class="none">
          <span><Icon name="check" size={26} /></span>
          <b>{t("nothing_open")}</b>
          <p>{t("nothing_hint")}</p>
        </div>
      {/if}
    </div>
  </section>

  {#if paying}<Pay bind:this={dialogs.pay} what={paying} bills={open} {done} close={() => (paying = null)} />{/if}
  {#if splitting}<Split bind:this={dialogs.split} what={splitting} bills={open} done={parted} close={() => (splitting = null)} />{/if}
  {#if arguing}<Argue bind:this={dialogs.argue} what={arguing} done={argued} close={() => (arguing = null)} />{/if}
</div>

<style>
  .frame {
    position: relative;
    width: calc(620 * var(--u));
    height: calc(800 * var(--u));
    grid-template-rows: auto auto minmax(0, 1fr);
  }
  .hero {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    height: calc(118 * var(--u));
    padding: 0 calc(22 * var(--u));
    border-radius: calc(12 * var(--u));
    overflow: hidden;
    background:
      repeating-radial-gradient(circle at 104% 130%, rgba(255, 255, 255, 0.075) 0 calc(1 * var(--u)), transparent calc(1 * var(--u)) calc(13 * var(--u))),
      linear-gradient(105deg, #123a5b 0%, #0f4f7d 52%, #0a7ab8 100%);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.16), 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.09);
  }
  .hero::after {
    content: "";
    position: absolute;
    inset: 0;
    background: linear-gradient(105deg, #1a2233, #202a3c);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .hero.clear::after {
    opacity: 1;
  }
  .hero > * {
    position: relative;
    z-index: 1;
  }
  .sum {
    flex: 1 1 0;
    min-width: 0;
  }
  .line {
    display: grid;
    height: calc(22 * var(--u));
    font-size: calc(13.5 * var(--u));
    line-height: calc(22 * var(--u));
    color: rgba(255, 255, 255, 0.78);
  }
  .line > span {
    grid-area: 1 / 1;
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    white-space: nowrap;
  }
  .line .good {
    color: #b4f3d3;
  }
  .line .bad {
    color: #ffc2c2;
  }
  strong {
    display: block;
    font-family: var(--font-head);
    font-size: calc(40 * var(--u));
    font-weight: 600;
    line-height: 1.3;
    letter-spacing: -0.02em;
    color: #fff;
  }
  .hero .act {
    height: calc(46 * var(--u));
    padding: 0 calc(26 * var(--u));
    background-color: #fff;
    box-shadow: none;
    color: #0b3a5a;
    font-size: calc(14.5 * var(--u));
  }
  .hero .act:hover:not(:disabled) {
    background-color: #dcefff;
  }
  .hero .act:disabled {
    background-color: rgba(255, 255, 255, 0.6);
  }
  .hero .split,
  .hero .split:disabled {
    margin-right: calc(-6 * var(--u));
    padding: 0 calc(18 * var(--u));
    background-color: rgba(255, 255, 255, 0.14);
    color: #fff;
  }
  .hero .split:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.22);
  }
  .hero .act.away {
    opacity: 0;
    pointer-events: none;
  }
  .pane {
    overflow: hidden;
  }
  .list {
    height: 100%;
    padding: calc(6 * var(--u)) calc(20 * var(--u)) calc(14 * var(--u));
    overflow-y: auto;
  }
  h2 {
    margin: calc(20 * var(--u)) 0 calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--text-2);
  }
  h2.first {
    margin-top: calc(10 * var(--u));
  }
  .old {
    display: flex;
    align-items: baseline;
    gap: calc(10 * var(--u));
    height: calc(38 * var(--u));
    line-height: calc(38 * var(--u));
    font-size: calc(13.5 * var(--u));
  }
  .old span {
    flex: 0 1 auto;
    min-width: 0;
  }
  .old em {
    flex: 1 0 auto;
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .old b {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .old button {
    align-self: center;
    height: calc(28 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: 1;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .old button:hover {
    background-color: rgba(255, 255, 255, 0.13);
    color: var(--text);
  }
  .verdict {
    margin: calc(-7 * var(--u)) 0 calc(8 * var(--u));
    font-size: calc(12.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
  .plan {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(50 * var(--u));
    border-bottom: calc(1 * var(--u)) solid var(--line);
    font-size: calc(14 * var(--u));
    font-weight: 600;
  }
  .plan > :global(svg) {
    color: var(--accent);
  }
  .plan span {
    flex: 1 1 0;
    min-width: 0;
  }
  .plan em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    font-weight: 400;
    color: var(--muted);
  }
  .void .old span,
  .void .old b {
    color: var(--muted);
    text-decoration: line-through;
    text-decoration-color: rgba(255, 255, 255, 0.28);
  }
  .older {
    width: 100%;
    margin-top: calc(10 * var(--u));
  }
  .none {
    height: calc(420 * var(--u));
    display: grid;
    align-content: center;
    justify-items: center;
    font-size: calc(13.5 * var(--u));
    color: var(--muted);
  }
  .none span {
    width: calc(64 * var(--u));
    height: calc(64 * var(--u));
    display: grid;
    place-items: center;
    margin-bottom: calc(14 * var(--u));
    border-radius: 50%;
    background: rgba(62, 207, 142, 0.13);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(62, 207, 142, 0.35);
    color: var(--ok);
  }
  .none b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .none p {
    margin: calc(4 * var(--u)) 0 0;
  }
  @media (prefers-reduced-motion: reduce) {
    .hero::after {
      transition: none;
    }
  }
</style>
