<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/state.svelte.js";
  import { act } from "../lib/game.svelte.js";
</script>

<button type="button" class="r-pill shut" onclick={() => act.close()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={15} /></button>

<style>
  .shut {
    flex-shrink: 0;
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u)) 0 calc(6 * var(--u));
  }
  kbd {
    padding: calc(2 * var(--u)) calc(9 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
</style>
