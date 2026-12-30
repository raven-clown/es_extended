<script>
  import Icon from "./Icon.svelte";

  let { sign, lit = false, off = false, press, children } = $props();
</script>

<button class="r-pill key" class:lit class:off aria-disabled={off} aria-pressed={lit} onclick={press}>
  <Icon name={sign} size={19} />{@render children()}
</button>

<style>
  .key {
    position: relative;
    isolation: isolate;
    flex: 1;
    height: calc(48 * var(--u));
    font-size: calc(16 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .key::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -1;
    border-radius: inherit;
    background:
      linear-gradient(180deg, rgba(var(--accent-rgb), 0.26), rgba(var(--accent-rgb), 0.5)),
      #0a0c13;
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) var(--accent),
      0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.12),
      0 0 calc(17 * var(--u)) calc(-2 * var(--u)) rgba(var(--accent-rgb), 0.5);
    opacity: 0;
    transition: opacity var(--r-dur) var(--ease);
  }
  .key.lit {
    color: #ffffff;
  }
  .key.lit::before {
    opacity: 1;
  }
  .key.off {
    color: var(--muted);
    cursor: default;
  }
  .key:focus-visible {
    outline: calc(2 * var(--u)) solid var(--lit);
    outline-offset: calc(4 * var(--u));
  }
</style>
