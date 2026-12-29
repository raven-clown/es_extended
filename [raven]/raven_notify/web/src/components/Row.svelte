<script>
  import { onMount } from "svelte";
  import { fold } from "../lib/fold.js";
  import { inkOf } from "../lib/look.js";

  // side is the way the row makes room: "height" in a list, "width" when the rows stand next to each other
  let { entry, color, design, kind = "", side = "height", children } = $props();

  let row;
  let entered = $state(false);
  let folded = false;
  const open = $derived(entered && entry.open);

  onMount(() => {
    fold(row, true, side, 0);
    let frame = requestAnimationFrame(() => {
      frame = requestAnimationFrame(() => (entered = true));
    });
    return () => cancelAnimationFrame(frame);
  });

  $effect(() => {
    if (entry.open === !folded) return;
    folded = !entry.open;
    fold(row, entry.open, side);
  });
</script>

<div class="t-row" class:beside={side === "width"} bind:this={row} style="--kind:{color};{inkOf(color)}">
  <div class="slot">
    <div class="{design.panel ? 'card' : 'free'} t-toast {kind}" class:is-open={open}>
      {@render children()}
    </div>
  </div>
</div>
