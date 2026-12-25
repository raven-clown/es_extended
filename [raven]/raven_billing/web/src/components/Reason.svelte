<script>
  import { tick } from "svelte";
  import { ui } from "../lib/ui.svelte.js";
  import { digits, num } from "../lib/format.js";

  let { label, hint = "", on = false, full = false, fixed = false, bad = false, amount = 0, start = 0, toggle, change, most = 0, words = "", say = null } = $props();

  let price = $state();
  let text = $state();

  async function press() {
    const was = on;
    toggle();
    if (was || fixed) return;
    await tick();
    (say ? text : price)?.focus({ preventScroll: true });
    if (!say) price?.select();
  }

  function type(e) {
    const node = e.currentTarget;
    const after = node.value.slice(node.selectionEnd).replace(/\D/g, "").length;
    const plain = digits(node.value);
    change(Number(plain) || 0);
    const shown = plain ? num(plain) : "";
    node.value = shown;
    let place = shown.length;
    for (let left = after; left > 0 && place > 0; place -= 1) if (/\d/.test(shown[place - 1])) left -= 1;
    node.setSelectionRange(place, place);
  }
</script>

<div class="reason" class:on class:bad class:full={full && !on}>
  <button type="button" class="face" aria-pressed={on} aria-label={label} disabled={full && !on} onclick={press}></button>
  <span class="names" class:one={!hint}>
    {#if say}
      <b class="cut" class:gone={on}>{label}</b>
      <input class="words" class:gone={!on} bind:this={text} tabindex={on ? 0 : -1} maxlength={most} placeholder={hint} aria-label={hint} value={words} oninput={(e) => say(e.currentTarget.value)} />
    {:else}
      <b class="cut">{label}</b>
      {#if hint}<em class="cut">{hint}</em>{/if}
    {/if}
  </span>
  <span class="price" class:gone={!on && !start}>
    <i>{ui.currency}</i>
    {#if fixed}
      <b>{num(start)}</b>
    {:else}
      <span class="fit"><u>{num(on ? amount : start)}</u><input bind:this={price} inputmode="numeric" maxlength="15" tabindex={on ? 0 : -1} readonly={!on} placeholder="0" aria-label={label} value={on ? (amount ? num(amount) : "") : num(start)} oninput={type} /></span>
    {/if}
  </span>
</div>

<style>
  .reason {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: calc(7 * var(--u));
    background: var(--paper-field);
    color: var(--ink);
    transition: opacity var(--dur-fast) var(--ease);
  }
  .reason + :global(.reason) {
    margin-top: calc(6 * var(--u));
  }
  .reason::before {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: #fff;
    box-shadow: 0 0 0 calc(1.5 * var(--u)) var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .reason.on::before {
    opacity: 1;
  }
  .reason.bad::before {
    box-shadow: 0 0 0 calc(1.5 * var(--u)) var(--ink-red);
  }
  .reason.full {
    opacity: 0.5;
  }
  .reason:not(.on):not(.full):hover {
    background: rgba(38, 52, 78, 0.11);
  }
  .face {
    position: absolute;
    inset: 0;
    border: 0;
    border-radius: inherit;
    background: none;
    cursor: pointer;
  }
  .face:disabled {
    cursor: default;
  }
  .names,
  .price {
    position: relative;
    pointer-events: none;
  }
  .names {
    flex: 1 1 0;
    min-width: 0;
  }
  .names b,
  .names em {
    display: block;
    line-height: 1.5;
  }
  .names b {
    font-size: calc(14 * var(--u));
    font-weight: 600;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .names em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--ink-3);
  }
  .bad .names em {
    color: var(--ink-red);
  }
  .words {
    position: absolute;
    inset: calc(-6 * var(--u)) 0;
    width: 100%;
    padding: 0;
    border: 0;
    background: none;
    color: var(--ink);
    font-family: var(--font-body);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    user-select: text;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .words::placeholder {
    font-weight: 400;
    color: var(--ink-3);
  }
  .gone {
    opacity: 0;
    pointer-events: none !important;
  }
  .on .words,
  .on .fit input {
    pointer-events: auto;
  }
  .price {
    flex-shrink: 0;
    display: flex;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    line-height: calc(30 * var(--u));
    color: var(--ink-3);
    transition:
      color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .on .price {
    color: var(--ink);
  }
  .price i {
    font-style: normal;
  }
  .price b {
    font-weight: 600;
  }
  .fit {
    position: relative;
  }
  .fit::after {
    content: "";
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(1 * var(--u));
    height: calc(1.5 * var(--u));
    background: rgba(var(--accent-rgb), 0.75);
    opacity: 0;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .on .fit::after {
    opacity: 1;
  }
  .bad .fit::after {
    background: var(--ink-red);
  }
  .fit u {
    visibility: hidden;
    text-decoration: none;
  }
  .fit input {
    position: absolute;
    left: 0;
    top: 0;
    width: calc(100% + 6 * var(--u));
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
  @media (prefers-reduced-motion: reduce) {
    .reason,
    .reason::before,
    .names b,
    .words {
      transition: none;
    }
  }
</style>
