<script>
  import Icon from "./Icon.svelte";

  let { value = 0, max = 0, onchange, label = "" } = $props();
</script>

<div class="small" class:on={value > 0}>
  <button type="button" class="r-knob" disabled={value <= 0} onclick={() => onchange(value - 1)} aria-label="{label} -"><Icon name="minus" size={12} /></button>
  <span>{value}</span>
  <button type="button" class="r-knob" disabled={value >= max} onclick={() => onchange(value + 1)} aria-label="{label} +"><Icon name="plus" size={12} /></button>
</div>

<style>
  .small {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(2 * var(--u));
    padding: calc(3 * var(--u));
    border-radius: 999px;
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
    width: calc(22 * var(--u));
    height: calc(22 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    span {
      transition: none;
    }
  }
</style>
