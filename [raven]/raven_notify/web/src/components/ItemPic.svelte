<script>
  let { item, images } = $props();

  const list = $derived.by(() => {
    if (item.image) return [item.image];
    if (!item.name || !images?.images) return [];
    const at = (name) => `${images.images}/${encodeURIComponent(name)}.${images.ext || "png"}`;
    const lower = item.name.toLowerCase();
    return lower === item.name ? [at(item.name)] : [at(item.name), at(lower)];
  });
  const initial = $derived((Array.from(item.label.trim())[0] || "?").toUpperCase());

  let failed = $state(0);
</script>

<span class="pic" class:letter={!list[failed]}>
  {#if list[failed]}
    <img src={list[failed]} alt="" onerror={() => (failed += 1)} />
  {:else}
    {initial}
  {/if}
</span>
