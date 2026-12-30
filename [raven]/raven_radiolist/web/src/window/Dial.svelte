<script>
  // The frequency as on a radio: the scale runs behind the needle, the number stands in front
  import { clean, read, shiftBy } from "./frequency.js";
  import { fill } from "../dom.js";

  let { value = $bindable(""), setup, label } = $props();
  const limits = $derived(setup.window);
  let shift = $state(0);
  let field = $state(null);
  let before = null;
  // The point takes less room than a digit
  const chars = $derived(Math.max(value.length - (value.includes(".") ? 0.5 : 0), 2));

  $effect(() => {
    const now = read(value, 0, Infinity);
    shift += shiftBy(before, now);
    if (now !== null) before = now;
  });

  function type(event) {
    const node = event.currentTarget;
    const at = node.selectionStart;
    const text = clean(node.value, limits.decimals);
    const moved = node.value.length - text.length;
    node.value = text;
    if (moved > 0 && at !== null) node.setSelectionRange(Math.max(0, at - moved), Math.max(0, at - moved));
    value = text;
  }

  export function focus() {
    field?.focus({ preventScroll: true });
    field?.select();
  }
</script>

<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_noninteractive_element_interactions -->
<label class="dial-well r-well">
  <span class="ticks" style:--shift={shift}></span>
  <span class="pin"></span>
  <span class="dial-line">
    <input bind:this={field} class="dial-field" type="text" inputmode="decimal" {value} oninput={type} style:--chars={chars} aria-label={label} spellcheck="false" autocomplete="off" />
    <span class="unit">{fill(setup.texts.mhz, "").trim()}</span>
  </span>
  <span class="dial-hint">{fill(setup.texts.frequency_hint, limits.min, limits.max)}</span>
</label>
