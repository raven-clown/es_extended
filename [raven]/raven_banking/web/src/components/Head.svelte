<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/bank.svelte.js";

  let { icon, title, close, children } = $props();
</script>

<header>
  <span class="ic"><Icon name={icon} size={21} /></span>
  <div class="names">
    <h1>{title}</h1>
    <p>{@render children?.()}</p>
  </div>
  <button type="button" class="shut" onclick={() => close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={14} /></button>
</header>

<style>
  header {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(44 * var(--u));
  }
  .ic {
    flex-shrink: 0;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(12 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--accent);
  }
  .names {
    flex: 1 1 0;
    min-width: 0;
  }
  h1,
  p {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  h1 {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.45;
  }
  p {
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  p :global(b) {
    margin-left: calc(3 * var(--u));
    font-weight: 600;
    color: var(--money);
  }
  .shut {
    flex-shrink: 0;
    height: calc(34 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: 0 calc(11 * var(--u)) 0 calc(6 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .shut:hover {
    background: var(--surface-3);
    color: var(--text);
  }
  kbd {
    padding: calc(3 * var(--u)) calc(7 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.08);
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 600;
    line-height: 1.3;
  }
</style>
