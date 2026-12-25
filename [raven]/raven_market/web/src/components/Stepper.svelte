<script>
  import Count from "./Count.svelte";
  import Icon from "./Icon.svelte";
  import { hold } from "../lib/hold.js";
  import { fewer } from "../lib/rules.js";
  import { t } from "../lib/ui.svelte.js";

  // max is the end, reach what the button Max jumps to: what can be paid as well. least is 0 where the last one can be taken away
  let { value, onchange, max = 1, reach = max, least = 1, small = false, label = "" } = $props();

  const top = $derived(Math.max(1, Math.min(reach, max)));
</script>

<div class="stepper" class:small>
  <button type="button" disabled={value <= least} use:hold={(step, held) => onchange(fewer(value, step, held, least))} aria-label={t("less")}><Icon name="minus" /></button>
  <Count {value} {max} {onchange} {label} disabled={max <= 1 && value <= 1} />
  <button type="button" disabled={value >= max} use:hold={(step) => onchange(Math.min(max, value + step))} aria-label={t("more")}><Icon name="plus" /></button>
  <button type="button" class="most" disabled={value === top || max < 1} onclick={() => onchange(top)}>{t("most")}</button>
</div>

<style>
  .stepper {
    --high: calc(40 * var(--u));
    display: grid;
    grid-template-columns: var(--high) minmax(0, 1fr) var(--high) auto;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: calc(4 * var(--u));
    border-radius: calc(9 * var(--u));
    background: var(--control);
  }
  button {
    display: grid;
    place-items: center;
    height: var(--high);
    border: 0;
    border-radius: calc(6 * var(--u));
    background: transparent;
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  button:hover:not(:disabled) {
    background-color: var(--control-on);
  }
  button:disabled {
    opacity: 0.38;
    cursor: default;
  }
  .most {
    padding: 0 calc(12 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
  }
  .small {
    --high: calc(26 * var(--u));
    --count: calc(14.5 * var(--u));
    gap: 0;
    padding: calc(2 * var(--u));
    border-radius: calc(7 * var(--u));
  }
  .small button {
    border-radius: calc(5 * var(--u));
  }
  .small .most {
    padding: 0 calc(8 * var(--u));
    font-size: calc(13 * var(--u));
  }
</style>
