<script>
  import Icon from "./Icon.svelte";
  import { hold } from "../lib/hold.js";
  import { t } from "../lib/ui.svelte.js";

  // Less, the number itself to type in, more. onstep gets how far, so a list with holes in it knows the next one
  let { value, min = 0, max = 0, onstep, onset, label = "", none = "" } = $props();

  let typed = $state(null);

  function done() {
    const next = typed === null || typed === "" ? null : Number(typed);
    typed = null;
    if (next !== null && next !== value) onset(Math.min(max, Math.max(min, next)));
  }
  function key(e) {
    e.stopPropagation();
    if (e.key === "Enter") e.currentTarget.blur();
    else if (e.key === "Escape") {
      typed = null;
      e.currentTarget.blur();
    } else if (e.key === "ArrowUp") onstep(1);
    else if (e.key === "ArrowDown") onstep(-1);
  }
</script>

<div class="step">
  <button type="button" use:hold={(step) => onstep(-step)} disabled={value <= min} aria-label={t("less")}><Icon name="back" size={16} /></button>
  <input
    inputmode="numeric"
    maxlength="5"
    aria-label={label}
    value={typed ?? (value < 0 ? none : value)}
    onfocus={(e) => e.currentTarget.select()}
    oninput={(e) => (typed = e.currentTarget.value = e.currentTarget.value.replace(/\D/g, ""))}
    onblur={done}
    onkeydown={key}
  />
  <button type="button" use:hold={(step) => onstep(step)} disabled={value >= max} aria-label={t("more")}><Icon name="next" size={16} /></button>
</div>

<style>
  .step {
    display: grid;
    grid-template-columns: calc(32 * var(--u)) calc(52 * var(--u)) calc(32 * var(--u));
    height: calc(38 * var(--u));
    padding: calc(3 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--control);
  }
  button {
    display: grid;
    place-items: center;
    padding: 0;
    border: 0;
    border-radius: calc(6 * var(--u));
    background: none;
    color: var(--text-2);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  button:hover:not(:disabled) {
    background-color: var(--control-on);
    color: var(--text);
  }
  button:disabled {
    opacity: 0.35;
    cursor: default;
  }
  input {
    min-width: 0;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 700;
    text-align: center;
  }
</style>
