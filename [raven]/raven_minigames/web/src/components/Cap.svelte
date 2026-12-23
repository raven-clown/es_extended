<script>
  import { ARROWS, labelOf } from "../lib/keys.js";

  let { key, small = false, down = false, now = false, state = "" } = $props();
</script>

<span class="cap {state}" class:small class:down class:now>
  {#if key in ARROWS}
    <svg viewBox="0 0 24 24" style="transform:rotate({ARROWS[key]}deg)" aria-label={key}><path d="M12 19V5M5.500 11.500 12 5l6.500 6.500" /></svg>
  {:else}
    {labelOf(key)}
  {/if}
</span>
