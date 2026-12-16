<script>
  import { tabsPill } from "../lib/motion.js";

  let { options = [], value = $bindable(), onchange } = $props();

  const index = $derived(options.findIndex((o) => o.value === value));
</script>

<div class="seg t-tabs" role="tablist" use:tabsPill={index}>
  <span class="t-tabs-pill" aria-hidden="true"></span>
  {#each options as o (o.value)}
    <button
      type="button"
      class="t-tab"
      role="tab"
      aria-selected={o.value === value ? "true" : "false"}
      disabled={o.disabled}
      onclick={() => {
        value = o.value;
        onchange?.(o.value);
      }}>{o.label}</button
    >
  {/each}
</div>
