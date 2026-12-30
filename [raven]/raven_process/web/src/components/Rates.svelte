<script>
  import { span } from "../lib/rules.js";

  // at counts from 1. With onpick they are buttons
  let { labels, at, onpick } = $props();
  const shown = $derived(span(labels.length, at));
</script>

<div class="rates" style="--n:{shown.length};--at:{at - shown[0] - 1}">
  <i class="r-on mark"></i>
  {#each shown as i}
    <svelte:element this={onpick ? "button" : "span"} class="rate" class:now={i === at - 1} onclick={onpick ? () => onpick(i) : undefined} role={onpick ? "button" : undefined}>{labels[i]}</svelte:element>
  {/each}
</div>

<style>
  .rates {
    position: relative;
    display: grid;
    grid-template-columns: repeat(var(--n), minmax(0, 1fr));
    padding: calc(4 * var(--k));
    border-radius: 999px;
    background: linear-gradient(180deg, rgba(10, 12, 19, 0.92), rgba(18, 21, 30, 0.92));
    box-shadow:
      inset 0 0 0 1px rgba(255, 255, 255, 0.14),
      inset 0 calc(2 * var(--k)) calc(5 * var(--k)) rgba(0, 0, 0, 0.6);
  }
  .mark {
    position: absolute;
    left: calc(4 * var(--k));
    top: calc(4 * var(--k));
    bottom: calc(4 * var(--k));
    width: calc((100% - 8 * var(--k)) / var(--n));
    border-radius: 999px;
    box-shadow: inset 0 0 0 calc(1.5 * var(--k)) var(--accent);
    transform: translateX(calc(var(--at) * 100%));
    transition: transform var(--in) var(--ease);
  }
  .rate {
    position: relative;
    overflow: hidden;
    height: calc(30 * var(--k));
    padding: 0 calc(16 * var(--k));
    border: 0;
    border-radius: 999px;
    background: none;
    font-weight: 600;
    font-size: calc(15 * var(--k));
    line-height: calc(30 * var(--k));
    text-align: center;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--muted);
    transition: color var(--in) var(--ease);
  }
  button.rate {
    cursor: pointer;
  }
  button.rate:hover {
    color: var(--text);
  }
  .rate.now {
    color: #ffffff;
  }
</style>
