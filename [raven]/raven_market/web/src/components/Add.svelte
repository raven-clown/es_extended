<script>
  import Count from "./Count.svelte";
  import Icon from "./Icon.svelte";
  import { priceSize } from "../lib/format.js";
  import { hold } from "../lib/hold.js";
  import { fewer } from "../lib/rules.js";
  import { t } from "../lib/ui.svelte.js";

  // The foot of a card: the price and a plus. With one in the cart the price makes room for the amount
  let { value = 0, max = 1, onchange, name = "", price = "" } = $props();
</script>

<div class="add r-pill" class:in={value > 0}>
  <span class="price cut" style="--size:{priceSize(price.length)}">{price}</span>
  <button type="button" class="r-knob minus" disabled={value < 1} tabindex={value ? 0 : -1} use:hold={(step, held) => onchange(fewer(value, step, held, 0))} aria-label={`${t("less")} ${name}`}>
    <Icon name="minus" size={15} />
  </button>
  <div class="number"><Count {value} {max} {onchange} label={`${t("amount")} ${name}`} disabled={!value || (max <= 1 && value <= 1)} /></div>
  <button type="button" class="r-knob plus" disabled={value >= max} use:hold={(step) => onchange(Math.min(max, value + step))} aria-label={`${t("more")} ${name}`}>
    <Icon name="plus" size={15} />
  </button>
</div>

<style>
  .add {
    --count: calc(15 * var(--u));
    position: relative;
    display: block;
    height: calc(32 * var(--u));
    padding: 0;
  }
  .price {
    position: absolute;
    top: 0;
    bottom: 0;
    left: calc(6 * var(--u));
    right: calc(32 * var(--u));
    font-family: var(--font-head);
    font-size: calc(var(--size) * var(--u));
    font-weight: 600;
    line-height: calc(32 * var(--u));
    text-align: center;
    color: var(--money);
    transition: opacity var(--dur) var(--ease);
  }
  button {
    position: absolute;
    top: calc(3 * var(--u));
    pointer-events: auto;
  }
  .plus {
    right: calc(3 * var(--u));
  }
  .minus {
    left: calc(3 * var(--u));
  }
  .number {
    position: absolute;
    top: 0;
    bottom: 0;
    left: calc(31 * var(--u));
    right: calc(31 * var(--u));
    display: grid;
    align-items: center;
    pointer-events: auto;
    transition: opacity var(--dur) var(--ease);
  }
  .in .price,
  .add:not(.in) .minus,
  .add:not(.in) .number {
    opacity: 0;
    pointer-events: none;
  }
</style>
