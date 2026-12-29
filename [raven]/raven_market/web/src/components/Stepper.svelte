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

<div class="stepper r-pill" class:small>
  <button type="button" class="r-knob" disabled={value <= least} use:hold={(step, held) => onchange(fewer(value, step, held, least))} aria-label={t("less")}><Icon name="minus" size={small ? 14 : 18} /></button>
  <Count {value} {max} {onchange} {label} disabled={max <= 1 && value <= 1} />
  <button type="button" class="r-knob" disabled={value >= max} use:hold={(step) => onchange(Math.min(max, value + step))} aria-label={t("more")}><Icon name="plus" size={small ? 14 : 18} /></button>
  <button type="button" class="most" disabled={value === top || max < 1} onclick={() => onchange(top)}>{t("most")}</button>
</div>

<style>
  .stepper {
    --count: calc(20 * var(--u));
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto auto;
    gap: calc(4 * var(--u));
    height: calc(44 * var(--u));
    padding: 0 calc(4 * var(--u));
  }
  .stepper .r-knob {
    width: calc(36 * var(--u));
    height: calc(36 * var(--u));
  }
  .most {
    height: 100%;
    padding: 0 calc(12 * var(--u));
    border: 0;
    background: none;
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .most:hover:not(:disabled) {
    color: var(--lit);
  }
  .most:disabled {
    opacity: 0.4;
    cursor: default;
  }
  .stepper.small {
    --count: calc(14.5 * var(--u));
    gap: 0;
    height: calc(28 * var(--u));
    padding: 0 calc(3 * var(--u));
  }
  .stepper.small .r-knob {
    width: calc(22 * var(--u));
    height: calc(22 * var(--u));
  }
  .small .most {
    padding: 0 calc(8 * var(--u));
    font-size: calc(13 * var(--u));
  }
</style>
