<script>
  import { moves } from "../lib/game.svelte.js";

  let { size = 48, wide = 220 } = $props();
</script>

<div class="go" style="--s:{size};--w:{wide}">
  {#each moves() as m (m.key)}
    <button type="button" class:main={m.main} disabled={m.off} onclick={m.run}>{m.label}{#if m.times}<em>x{m.times}</em>{/if}</button>
  {/each}
</div>

<style>
  .go {
    display: flex;
    gap: calc(8 * var(--u));
  }
  button {
    flex: 1 1 auto;
    height: calc(var(--s) * var(--u));
    padding: 0 calc(22 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--surface-3);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(var(--s) * 0.34 * var(--u));
    font-weight: 600;
    white-space: nowrap;
    cursor: pointer;
    transition:
      transform var(--dur-fast) var(--ease),
      filter var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .main {
    min-width: calc(var(--w) * var(--u));
    background: var(--accent);
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.28),
      0 calc(8 * var(--u)) calc(26 * var(--u)) calc(-10 * var(--u)) rgba(var(--accent-rgb), 0.75);
    color: #04121d;
  }
  em {
    margin-left: calc(6 * var(--u));
    font-style: normal;
  }
  button:hover:not(:disabled) {
    filter: brightness(1.1);
  }
  button:active:not(:disabled) {
    transform: scale(0.97);
  }
  button:disabled {
    background: var(--surface-3);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    cursor: default;
  }
</style>
