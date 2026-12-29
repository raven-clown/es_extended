<script>
  import { tick } from "svelte";
  import Icon from "./Icon.svelte";
  import Paper from "./Paper.svelte";
  import { bank, call, t } from "../lib/bank.svelte.js";
  import { fill } from "../lib/format.js";

  let { slips, close, bare = false } = $props();

  let open = $state(false);
  let leaving = $state(false);
  let button = $state();
  let at = $state(0);
  let printing = $state(false);
  let said = $state(null);
  let timer = 0;

  const slip = $derived(slips[at]);
  const prints = $derived(!bare && bank.features.print && slip.account?.number && slip.row.id);

  $effect(() => {
    tick().then(() => {
      void button?.offsetWidth;
      open = true;
      button?.focus();
    });
    return () => clearTimeout(timer);
  });

  export function shut() {
    if (leaving) return;
    leaving = true;
    open = false;
    setTimeout(close, 150);
  }

  export function turn(by) {
    at = Math.min(slips.length - 1, Math.max(0, at + by));
  }

  async function print() {
    if (printing) return;
    printing = true;
    const answer = await call("print", { number: slip.account.number, id: slip.row.id });
    printing = false;
    clearTimeout(timer);
    said = answer?.text ? { text: answer.text, bad: !answer.ok } : null;
    timer = setTimeout(() => (said = null), 4000);
  }
</script>

<div class="over t-scrim" class:bare class:is-open={open} class:is-closing={leaving} role="presentation" onclick={(e) => e.target === e.currentTarget && shut()}>
  <div class="slip t-modal" class:is-open={open} class:is-closing={leaving} role="dialog" aria-modal="true" aria-label={slip.row.label}>
    <div class="papers">
      {#each slips as entry, i (i)}
        <div class="page" class:before={i < at} class:after={i > at} aria-hidden={i !== at}><Paper slip={entry} /></div>
      {/each}
    </div>
    <div class="low">
      {#if slips.length > 1}
        <div class="turn">
          <button type="button" disabled={at === 0} onclick={() => turn(-1)} aria-label={t("last_slip")}><Icon name="left" size={16} /></button>
          <span>{fill(t("new_count"), at + 1, slips.length)}</span>
          <button type="button" disabled={at === slips.length - 1} onclick={() => turn(1)} aria-label={t("next_slip")}><Icon name="right" size={16} /></button>
        </div>
      {/if}
      {#if prints}<button type="button" class="act" onclick={print}><Icon name="print" />{t("print")}</button>{/if}
      <button type="button" class="act" bind:this={button} onclick={shut}>{t("close")}</button>
    </div>
    <p class:in={said} class:bad={said?.bad} role="status">{said?.text ?? ""}</p>
  </div>
</div>

<style>
  .over {
    position: fixed;
    inset: 0;
    z-index: 5;
    display: grid;
    place-items: center;
    background: rgba(5, 8, 14, 0.62);
  }
  .over.bare {
    background: none;
  }
  .slip {
    position: relative;
    width: calc(360 * var(--u));
    display: grid;
    gap: calc(12 * var(--u));
  }
  .papers {
    display: grid;
  }
  .page {
    grid-area: 1 / 1;
    z-index: 1;
    min-width: 0;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .page.before,
  .page.after {
    z-index: 0;
    opacity: 0;
    pointer-events: none;
    transition:
      transform 0s linear var(--dur),
      opacity 0s linear var(--dur);
  }
  .page.before {
    transform: translateX(calc(-28 * var(--u)));
  }
  .page.after {
    transform: translateX(calc(28 * var(--u)));
  }
  .low {
    display: flex;
    gap: calc(8 * var(--u));
  }
  .low .act {
    flex: 1 1 0;
    height: calc(44 * var(--u));
    background: linear-gradient(180deg, #0d1018, #171b26);
  }
  .low .act:hover {
    background: linear-gradient(180deg, #151a26, #222838);
  }
  .turn {
    display: flex;
    align-items: center;
    height: calc(44 * var(--u));
    border-radius: 999px;
    background: linear-gradient(180deg, #0d1018, #171b26);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
  }
  .turn span {
    min-width: calc(64 * var(--u));
    text-align: center;
    white-space: nowrap;
  }
  .turn button {
    width: calc(40 * var(--u));
    height: 100%;
    display: grid;
    place-items: center;
    border: 0;
    border-radius: 50%;
    background: transparent;
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .turn button:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.08);
  }
  .turn button:disabled {
    opacity: 0.3;
    cursor: default;
  }
  p {
    position: absolute;
    top: 100%;
    left: 0;
    right: 0;
    margin: calc(10 * var(--u)) 0 0;
    text-align: center;
    font-size: calc(13.5 * var(--u));
    line-height: 1.5;
    color: var(--money);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  p.in {
    opacity: 1;
  }
  p.bad {
    color: #ff9c9c;
  }
  @media (prefers-reduced-motion: reduce) {
    .page,
    .turn button,
    p {
      transition: none;
    }
  }
</style>
