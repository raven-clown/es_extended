<script>
  import { bank, t } from "../lib/bank.svelte.js";
  import { digits, num } from "../lib/format.js";

  let { typed = $bindable(""), field = $bindable(), label = t("amount"), limit = "", bad = false, oninput = null } = $props();

  function type(e) {
    const node = e.currentTarget;
    const after = node.value.slice(node.selectionEnd).replace(/\D/g, "").length;
    typed = digits(node.value);
    oninput?.();
    const text = typed ? num(typed) : "";
    node.value = text;
    let place = text.length;
    for (let left = after; left > 0 && place > 0; place -= 1) if (/\d/.test(text[place - 1])) left -= 1;
    node.setSelectionRange(place, place);
  }
</script>

<label class="amount" class:bad style="--fit:{typed.length > 10 ? 25 : typed.length > 7 ? 31 : 38}">
  <span>{label}</span>
  <span class="big"><i class:on={typed}>{bank.currency}</i><span class="fit"><u>{typed ? num(typed) : "0"}</u><input bind:this={field} inputmode="numeric" maxlength="16" placeholder="0" aria-label={label} value={typed ? num(typed) : ""} oninput={type} /></span></span>
  <em>{limit}</em>
</label>

<style>
  .fit {
    position: relative;
  }
  .fit u {
    visibility: hidden;
    text-decoration: none;
    font-variant-numeric: tabular-nums;
  }
  .fit input {
    position: absolute;
    left: 0;
    top: 0;
    width: calc(100% + 8 * var(--u));
    height: 100%;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    letter-spacing: inherit;
    font-variant-numeric: tabular-nums;
    caret-color: var(--accent);
    user-select: text;
  }
  .fit input::placeholder {
    color: var(--faint);
  }
</style>
