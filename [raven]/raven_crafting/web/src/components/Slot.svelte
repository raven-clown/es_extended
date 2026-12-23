<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Thing from "./Thing.svelte";
  import { ui } from "../lib/state.svelte.js";
  import { labelOf } from "../lib/rules.js";
  import { amount } from "../lib/format.js";

  let { thing, need, lacking = false, tool = false, note = "" } = $props();

  const fmt = $derived((n) => (thing.kind === "account" ? amount(thing, n) : `x${amount(thing, n)}`));
</script>

<div class="slot" class:lacking>
  <span class="top">
    <span class="mark-tool">{#if tool}<Icon name="wrench" size={11} />{/if}</span>
    <b><SubtleNumber value={need} format={fmt} /></b>
  </span>
  <span class="art"><Thing {thing} /></span>
  <span class="name">{labelOf(thing, ui.names)}</span>
  <span class="note">{note}</span>
</div>

<style>
  .slot {
    flex: 0 0 calc((100% - (var(--n) - 1) * 8 * var(--u)) / var(--n));
    min-width: 0;
    height: calc(124 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(5 * var(--u)) calc(6 * var(--u)) calc(4 * var(--u));
    border-radius: calc(7 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
    text-align: center;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .lacking {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.4);
  }
  .top {
    width: 100%;
    height: calc(14 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    line-height: 1;
    white-space: nowrap;
  }
  .mark-tool {
    display: flex;
    color: var(--muted);
  }
  b {
    font-weight: 600;
  }
  .art {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    flex-shrink: 0;
  }
  .art :global(.ph) {
    width: 100%;
    height: 100%;
    background: none;
    box-shadow: none;
  }
  .name {
    width: 100%;
    margin-top: calc(2 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    font-weight: 500;
    line-height: 1.3;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .note {
    width: 100%;
    margin: auto 0;
    font-family: var(--font-body);
    font-size: calc(10 * var(--u));
    line-height: 1.25;
    color: var(--muted);
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
    transition: color var(--dur-fast) var(--ease);
  }
  .lacking .note {
    color: var(--red);
  }
  @media (prefers-reduced-motion: reduce) {
    .slot,
    .note {
      transition: none;
    }
  }
</style>
