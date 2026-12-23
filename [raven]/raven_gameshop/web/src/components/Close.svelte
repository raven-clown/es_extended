<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/state.svelte.js";
  import { act } from "../lib/game.svelte.js";
</script>

<button type="button" class="shut" onclick={() => act.close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={14} /></button>

<style>
  .shut {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(11 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow:
      var(--hi),
      inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  kbd {
    display: inline-flex;
    align-items: center;
    height: calc(18 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: calc(4 * var(--u));
    background: #0e1118;
    box-shadow: 0 0 0 1px var(--line-strong);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .shut:hover {
    color: var(--text);
  }
</style>
