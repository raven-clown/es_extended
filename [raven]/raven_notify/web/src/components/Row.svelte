<script>
  import { onMount } from "svelte";

  let { entry, color, kind = "", children } = $props();

  let entered = $state(false);
  const state = $derived(entered && entry.open ? "open" : "closed");

  onMount(() => {
    let frame = requestAnimationFrame(() => {
      frame = requestAnimationFrame(() => (entered = true));
    });
    return () => cancelAnimationFrame(frame);
  });
</script>

<div class="t-row" data-state={state} style="--kind:{color}">
  <div class="t-row-clip">
    <div class="slot">
      <div class="card t-toast {kind}" class:is-open={state === "open"}>
        {@render children()}
      </div>
    </div>
  </div>
</div>
