<script>
  import { ui } from "../lib/state.svelte.js";
  import Icon from "./Icon.svelte";

  // Asks once more before it does something that cannot be taken back
  let { label, icon = null, disabled = false, onsure } = $props();

  let asked = $state(false);
  let timer;

  function press() {
    clearTimeout(timer);
    if (asked) {
      asked = false;
      onsure();
      return;
    }
    asked = true;
    timer = setTimeout(() => (asked = false), 3000);
  }

  $effect(() => () => clearTimeout(timer));
</script>

<button type="button" class="act" class:bad={asked} {disabled} onclick={press}>
  {#if icon}<Icon name={icon} size={14} />{/if}
  {asked ? ui.config.locale.sure : label}
</button>
