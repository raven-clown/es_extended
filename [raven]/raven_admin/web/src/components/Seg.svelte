<script>
  let { options = [], value = $bindable(), onchange } = $props();

  const index = $derived(Math.max(0, options.findIndex((o) => o.value === value)));
</script>

<div class="seg" style="grid-template-columns: repeat({options.length}, minmax(0, 1fr));">
  <span class="thumb" style="width: calc((100% - 6 * var(--u)) / {options.length}); transform: translateX({index * 100}%);"></span>
  {#each options as o (o.value)}
    <button
      type="button"
      class:on={o.value === value}
      disabled={o.disabled}
      onclick={() => {
        value = o.value;
        onchange?.(o.value);
      }}>{o.label}</button
    >
  {/each}
</div>
