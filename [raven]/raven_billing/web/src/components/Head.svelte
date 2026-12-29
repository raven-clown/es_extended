<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/ui.svelte.js";

  let { icon, title, close, children } = $props();
</script>

<header>
  <span class="r-disc"><Icon name={icon} size={21} /></span>
  <div class="names">
    <h1 class="cut">{title}</h1>
    <p class="cut">{@render children?.()}</p>
  </div>
  <button type="button" class="r-pill shut" onclick={() => close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={14} /></button>
</header>

<style>
  header {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(44 * var(--u));
    padding: 0 0 0 calc(5 * var(--u));
  }
  .names {
    flex: 1 1 0;
    min-width: 0;
  }
  h1,
  p {
    margin: 0;
  }
  h1 {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.45;
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.35);
  }
  p {
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  p :global(b) {
    margin: 0 calc(12 * var(--u)) 0 calc(3 * var(--u));
    font-weight: 600;
    color: var(--money);
  }
  .shut {
    flex-shrink: 0;
    padding: 0 calc(12 * var(--u)) 0 calc(6 * var(--u));
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  kbd {
    padding: calc(3 * var(--u)) calc(9 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 600;
    line-height: 1.3;
  }
</style>
