<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/ui.svelte.js";

  let { close } = $props();
</script>

<button type="button" onclick={() => close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={15} /></button>

<style>
  button {
    flex-shrink: 0;
    height: calc(36 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(6 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--control);
    color: var(--text-2);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  button:hover {
    background-color: var(--control-on);
    color: var(--text);
  }
  kbd {
    padding: calc(3 * var(--u)) calc(8 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.09);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
</style>
