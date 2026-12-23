<script>
  import { dissolve } from "../lib/motion.js";

  let { key, class: cls = "", children } = $props();
</script>

<div class="swap {cls}">
  {#key key}
    <div class="layer" in:dissolve out:dissolve={{ leaves: true }}>{@render children()}</div>
  {/key}
</div>

<style>
  .swap {
    position: relative;
    min-width: 0;
  }
  .layer {
    min-width: 0;
    height: 100%;
  }
</style>
