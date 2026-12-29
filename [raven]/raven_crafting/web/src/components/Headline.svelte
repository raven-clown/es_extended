<script>
  import Swap from "./Swap.svelte";
  import TextSwap from "./TextSwap.svelte";
  import { amount } from "../lib/format.js";

  let { v } = $props();

  const main = $derived(v.gives[0]);
  const count = $derived(!main || main.count === 1 ? "" : main.kind === "account" ? amount(main, main.count) : `x${amount(main, main.count)}`);
</script>

<Swap key={v.recipe.index}>
  <h2>{v.title}{#if count}{" "}<span>{count}</span>{/if}</h2>
</Swap>
<Swap key={v.key}>
  <p class={v.line.kind} aria-live="polite"><TextSwap value={v.line.text}>{#snippet children(text)}{text}{/snippet}</TextSwap></p>
</Swap>

<style>
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: 1.25;
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.35);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  h2 span {
    color: var(--muted);
    font-weight: 500;
  }
  p {
    height: calc(34.8 * var(--u));
    margin: calc(3 * var(--u)) 0 0;
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    line-height: 1.45;
    color: var(--muted);
  }
  p.success {
    color: var(--ok);
  }
  p.warning {
    color: var(--warn);
  }
  p.error {
    color: var(--red);
  }
  p.info {
    color: var(--text-2);
  }
  p :global(.t-text-swap) {
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
</style>
