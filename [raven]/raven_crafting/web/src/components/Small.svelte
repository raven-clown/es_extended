<script>
  import Icon from "./Icon.svelte";

  let { value = 0, max = 0, onchange, label = "" } = $props();
</script>

<div class="small" class:on={value > 0}>
  <button type="button" disabled={value <= 0} onclick={() => onchange(value - 1)} aria-label="{label} -"><Icon name="minus" size={12} /></button>
  <span>{value}</span>
  <button type="button" disabled={value >= max} onclick={() => onchange(value + 1)} aria-label="{label} +"><Icon name="plus" size={12} /></button>
</div>

<style>
  .small {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(2 * var(--u));
    padding: calc(3 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  span {
    width: calc(22 * var(--u));
    text-align: center;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  .on span {
    color: var(--text);
  }
  button {
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    display: grid;
    place-items: center;
    border: 0;
    border-radius: calc(6 * var(--u));
    background: var(--surface-3);
    color: var(--text);
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  button:active:not(:disabled) {
    transform: scale(0.94);
  }
  button:disabled {
    opacity: 0.35;
    cursor: default;
  }
  @media (prefers-reduced-motion: reduce) {
    span,
    button {
      transition: none;
    }
  }
</style>
