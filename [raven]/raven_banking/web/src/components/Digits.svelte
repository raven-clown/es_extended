<script>
  import { digits, num } from "../lib/format.js";

  let { value = $bindable(), label, hint = "", money = false, most = 12, top = Infinity, bad = false, disabled = false } = $props();

  const text = $derived(value > 0 ? (money ? num(value) : String(value)) : "");

  function type(e) {
    const typed = digits(e.currentTarget.value, most);
    const plain = Number(typed) > top ? String(top) : typed;
    value = Number(plain) || 0;
    e.currentTarget.value = plain ? (money ? num(plain) : plain) : "";
  }
</script>

<label class:disabled>
  <span>{label}</span>
  <input class="field" class:bad inputmode="numeric" placeholder={hint} {disabled} value={text} oninput={type} />
</label>

<style>
  label {
    min-width: 0;
    display: grid;
    gap: calc(4 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .disabled {
    opacity: 0.4;
  }
  span {
    font-size: calc(12 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .field {
    height: calc(38 * var(--u));
    font-family: var(--font-head);
    font-weight: 600;
  }
  .field::placeholder {
    font-family: var(--font-body);
    font-weight: 400;
  }
  .bad {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.5);
  }
</style>
