<script>
  import { untrack } from "svelte";
  import { num } from "../lib/format.js";

  let { value = 0 } = $props();
  let shown = $state(untrack(() => value));
  let dir = $state(0);
  let tick = $state(0);

  $effect(() => {
    const v = value;
    if (v === shown) return;
    dir = v > shown ? 1 : -1;
    shown = v;
    tick += 1;
  });
</script>

<span class="num" class:moved={tick > 0} class:down={dir < 0}>
  {#key tick}
    <span class="digits">{num(shown)}</span>
  {/key}
</span>
