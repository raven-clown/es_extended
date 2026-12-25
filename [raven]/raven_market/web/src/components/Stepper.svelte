<script>
  import Icon from "./Icon.svelte";
  import { t } from "../lib/ui.svelte.js";
  import { digits } from "../lib/format.js";

  // reach is what Max jumps to, what can be paid or what is there. max is the end
  let { value = $bindable(1), max = 1, reach = max, label = "" } = $props();

  let field = $state();
  let typing = $state(false);

  const clamp = (n) => Math.min(Math.max(1, max), Math.max(1, Math.floor(Number(n)) || 1));

  function typed(e) {
    const text = digits(e.target.value);
    const next = text ? clamp(text) : 1;
    e.target.value = text ? String(next) : "";
    value = next;
  }

  $effect(() => {
    const text = String(value);
    if (field && !typing && field.value !== text) field.value = text;
  });

  function leave() {
    typing = false;
    field.value = String(value);
  }
</script>

<div class="stepper">
  <button type="button" disabled={value <= 1} onclick={(e) => (value = clamp(value - (e.shiftKey ? 10 : 1)))} aria-label="-1"><Icon name="minus" /></button>
  <input bind:this={field} inputmode="numeric" aria-label={label || t("amount")} disabled={max <= 1} oninput={typed} onfocus={() => { typing = true; field.select(); }} onblur={leave} />
  <button type="button" disabled={value >= max} onclick={(e) => (value = clamp(value + (e.shiftKey ? 10 : 1)))} aria-label="+1"><Icon name="plus" /></button>
  <button type="button" class="most" disabled={max <= 1 || value === clamp(reach)} onclick={() => (value = clamp(reach))}>{t("most")}</button>
</div>

<style>
  .stepper {
    display: grid;
    grid-template-columns: calc(40 * var(--u)) 1fr calc(40 * var(--u)) auto;
    align-items: center;
    gap: calc(4 * var(--u));
    height: calc(48 * var(--u));
    padding: calc(4 * var(--u));
    border-radius: calc(9 * var(--u));
    background: var(--control);
  }
  button {
    display: grid;
    place-items: center;
    height: calc(40 * var(--u));
    border: 0;
    border-radius: calc(6 * var(--u));
    background: transparent;
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease),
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
  input {
    width: 100%;
    min-width: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    text-align: center;
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
</style>
