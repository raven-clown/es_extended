<script>
  import { t } from "../lib/ui.svelte.js";
  import { digits } from "../lib/format.js";

  let { value, max, onchange, label = "", disabled = false } = $props();

  let field = $state();
  let typing = $state(false);

  function typed(e) {
    const text = digits(e.target.value);
    const next = Math.min(Math.max(1, max), Number(text) || 0);
    e.target.value = next ? String(next) : "";
    if (next) onchange(next);
  }

  $effect(() => {
    const text = String(value);
    // Zero is only there while the field fades away
    if (field && !typing && value > 0 && field.value !== text) field.value = text;
  });

  function leave() {
    typing = false;
    field.value = String(value);
  }

  function key(e) {
    if (e.key === "Enter") field.blur();
    else if (e.key === "ArrowUp" && value < max) onchange(value + 1);
    else if (e.key === "ArrowDown" && value > 1) onchange(value - 1);
    else return;
    e.preventDefault();
    if (e.key !== "Enter") field.value = String(value);
  }
</script>

<input
  bind:this={field}
  inputmode="numeric"
  aria-label={label || t("amount")}
  class:over={value > max}
  {disabled}
  oninput={typed}
  onkeydown={key}
  onfocus={() => {
    typing = true;
    field.select();
  }}
  onblur={leave}
/>

<style>
  input {
    width: 100%;
    min-width: 0;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-head);
    font-size: var(--count, calc(20 * var(--u)));
    font-weight: 600;
    text-align: center;
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
  .over {
    color: var(--red);
  }
</style>
