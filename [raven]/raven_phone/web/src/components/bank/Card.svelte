<script>
  import { account, money, nameOf } from "../../lib/bank.svelte.js";
  import { band } from "../../lib/money.js";
  import { phone } from "../../lib/phone.svelte.js";

  let { one, front = true, onclick = null } = $props();
  const hidden = $derived(phone.settings?.cover);
  const lines = $derived(band(one.number, 408, 206));
  const sum = $derived(hidden || one.balance === null ? "•••••" : money(one.balance));
</script>

<button class="card" class:front style:--c={one.color} {onclick} aria-pressed={front}>
  <svg viewBox="0 0 408 206" aria-hidden="true"><path d={lines} /></svg>
  <span class="top"><b class="cut">{nameOf(one)}</b><em class="cut">{sum}</em><small>{account(one.number)}</small></span>
  <strong class:long={sum.length > 13}>{sum}</strong>
</button>

<style>
  .card {
    position: relative;
    display: block;
    width: 100%;
    height: 206px;
    border-radius: 22px;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.2), rgba(255, 255, 255, 0) 46%), linear-gradient(rgba(6, 10, 20, 0.36), rgba(6, 10, 20, 0.58)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.34), inset 0 0 0 1px rgba(255, 255, 255, 0.07), 0 -8px 20px -12px rgba(0, 0, 0, 0.6), 0 18px 30px -18px rgba(0, 0, 0, 0.75);
  }
  svg {
    position: absolute;
    inset: 0;
    fill: none;
    stroke: #fff;
    stroke-width: 0.7;
    opacity: 0.26;
  }
  .top {
    position: absolute;
    left: 20px;
    right: 20px;
    top: 14px;
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    align-items: baseline;
    gap: 2px 14px;
  }
  b {
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
  }
  em {
    max-width: 200px;
    font: 500 calc(16px * var(--t)) / 1.4 var(--head);
    transition: opacity var(--dur) var(--ease);
  }
  .front em {
    opacity: 0;
  }
  small {
    grid-column: 1 / -1;
    font-size: calc(14px * var(--t));
    letter-spacing: 0.3px;
    color: rgba(255, 255, 255, 0.78);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .front small {
    opacity: 1;
  }
  strong {
    position: absolute;
    left: 20px;
    right: 20px;
    bottom: 16px;
    font: 600 43px / 1.25 var(--head);
    letter-spacing: -1px;
    white-space: nowrap;
  }
  .long {
    font-size: 34px;
  }
</style>
