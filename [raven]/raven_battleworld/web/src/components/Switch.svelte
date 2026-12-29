<script>
  let { on = false, label, disabled = false, onchange } = $props();
</script>

<button type="button" class="switch" role="switch" aria-checked={on} aria-label={label} {disabled} onclick={() => onchange?.(!on)}><i></i></button>

<style>
  .switch {
    position: relative;
    flex: none;
    width: calc(44 * var(--u));
    height: calc(26 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(13 * var(--u));
    background: rgba(255, 255, 255, 0.13);
    cursor: pointer;
    overflow: hidden;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.1);
  }
  .switch::before {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: var(--accent);
    opacity: 0;
    transition: opacity 250ms var(--ease);
  }
  i {
    position: absolute;
    left: calc(3 * var(--u));
    top: calc(3 * var(--u));
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    border-radius: 50%;
    background: #fff;
    transition: transform 250ms var(--ease);
  }
  [aria-checked="true"]::before {
    opacity: 1;
  }
  [aria-checked="true"] i {
    transform: translateX(calc(18 * var(--u)));
  }
  .switch:disabled {
    cursor: default;
    opacity: 0.55;
  }
</style>
