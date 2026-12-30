<script>
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { labelOf } from "../lib/rules.js";
  import { amount } from "../lib/format.js";

  let { thing, have = null, need = null, note = "", tool = false, price = true, end } = $props();

  const lacking = $derived(have != null && have < need);
  const fmt = $derived((n) => amount(thing, n));
</script>

<div class="part" class:lacking>
  <span class="well"><Thing {thing} {price} /></span>
  <span class="text">
    <span class="name">{labelOf(thing, ui.names)}</span>
    {#if note}<span class="note">{#if tool}<Icon name="wrench" size={10} />{/if}{note}</span>{/if}
  </span>
  {#if end}
    {@render end()}
  {:else if have != null}
    <span class="count"><b><SubtleNumber value={have} format={fmt} /></b><i>/ <SubtleNumber value={need} format={fmt} /></i></span>
  {/if}
</div>

<style>
  .part {
    min-width: 0;
    height: calc(46 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    padding: calc(5 * var(--u)) calc(10 * var(--u)) calc(5 * var(--u)) calc(6 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .lacking {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--red-rgb), 0.45), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .well {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    flex-shrink: 0;
    padding: calc(3 * var(--u));
    border-radius: calc(9 * var(--u));
    background: rgba(5, 7, 12, 0.5);
  }
  .well :global(.ph) {
    width: 100%;
    height: 100%;
    background: none;
    box-shadow: none;
  }
  .well :global(.ph span) {
    font-size: calc(14 * var(--u));
  }
  .text {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
  }
  .name,
  .note {
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .name {
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    line-height: 1.4;
  }
  .note {
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    line-height: 1.35;
    color: var(--muted);
  }
  .note :global(.icon) {
    display: inline-block;
    margin-right: calc(4 * var(--u));
    vertical-align: calc(-1 * var(--u));
  }
  .count {
    flex-shrink: 0;
    display: inline-flex;
    align-items: baseline;
    gap: calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    white-space: nowrap;
  }
  b {
    font-weight: 600;
    transition: color var(--dur-fast) var(--ease);
  }
  i {
    font-style: normal;
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .lacking b {
    color: var(--red);
  }
  @media (prefers-reduced-motion: reduce) {
    .part,
    b {
      transition: none;
    }
  }
</style>
