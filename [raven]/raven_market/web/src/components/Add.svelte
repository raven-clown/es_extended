<script>
  import Count from "./Count.svelte";
  import Icon from "./Icon.svelte";
  import { hold } from "../lib/hold.js";
  import { fewer } from "../lib/rules.js";
  import { t } from "../lib/ui.svelte.js";

  // The amount on a card. Nothing in the cart: all of it is a plus. After that the plus moves over for the number
  let { value = 0, max = 1, onchange, name = "" } = $props();
</script>

<div class="add" class:in={value > 0}>
  <button type="button" class="plus" disabled={value >= max} use:hold={(step) => onchange(Math.min(max, value + step))} aria-label={`${t("more")} ${name}`}>
    <span><Icon name="plus" size={16} /></span>
  </button>
  <button type="button" class="minus" disabled={value < 1} tabindex={value ? 0 : -1} use:hold={(step, held) => onchange(fewer(value, step, held, 0))} aria-label={`${t("less")} ${name}`}>
    <Icon name="minus" size={16} />
  </button>
  <div class="number"><Count {value} {max} {onchange} label={`${t("amount")} ${name}`} disabled={!value || (max <= 1 && value <= 1)} /></div>
</div>

<style>
  .add {
    --count: calc(14.5 * var(--u));
    --end: calc(30 * var(--u));
    position: relative;
    height: calc(30 * var(--u));
    border-radius: calc(7 * var(--u));
    background: var(--control);
  }
  button {
    position: absolute;
    top: 0;
    bottom: 0;
    border: 0;
    border-radius: inherit;
    background: transparent;
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur) var(--ease);
  }
  .plus {
    right: 0;
    width: 100%;
  }
  .in .plus {
    width: var(--end);
  }
  .plus span {
    position: absolute;
    top: 0;
    right: 0;
    display: grid;
    place-items: center;
    width: var(--end);
    height: 100%;
    transform: translateX(calc((var(--end) - var(--wide)) / 2));
    transition: transform var(--dur) var(--ease);
  }
  .in .plus span {
    transform: translateX(0);
  }
  .minus {
    left: 0;
    display: grid;
    place-items: center;
    width: var(--end);
    padding: 0;
  }
  button:hover:not(:disabled) {
    background-color: var(--control-on);
  }
  .in button:disabled {
    opacity: 0.38;
    cursor: default;
  }
  .number {
    position: absolute;
    top: 0;
    bottom: 0;
    left: var(--end);
    right: var(--end);
    display: grid;
    align-items: center;
    transition: opacity var(--dur) var(--ease);
  }
  .add:not(.in) .minus,
  .add:not(.in) .number {
    opacity: 0;
    pointer-events: none;
  }
</style>
