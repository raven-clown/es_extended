<script>
  import { money } from "../lib/ui.svelte.js";
  import { more } from "../lib/scroll.js";

  let { label, items, value, choose } = $props();
</script>

<div class="places fade" role="radiogroup" aria-label={label} use:more>
  {#each items as item (item.key)}
    <button type="button" role="radio" aria-checked={item.key === value} onclick={() => choose(item)}>
      <span class="dot"></span><span class="name cut">{item.name}</span><b>{money(item.have)}</b>
    </button>
  {/each}
</div>

<style>
  .places {
    max-height: calc(var(--rows, 5) * 40 * var(--u));
    margin: 0 calc(-10 * var(--u));
    overflow-y: auto;
  }
  button {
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
  button:hover {
    background-color: rgba(255, 255, 255, 0.05);
  }
  button[aria-checked="true"] {
    background-color: rgba(255, 255, 255, 0.075);
    color: var(--text);
  }
  .name {
    flex: 1 1 0;
    min-width: 0;
  }
  b {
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
  @media (prefers-reduced-motion: reduce) {
    .dot::after {
      transition: none;
    }
  }
</style>
