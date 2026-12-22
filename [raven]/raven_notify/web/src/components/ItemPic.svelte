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

  let missing = $state.raw([]);
  const src = $derived(list.find((address) => !missing.includes(address)));
</script>

<span class="pic">
  {#if src}
    <img {src} alt="" onerror={() => (missing = [...missing, src])} />
  {:else}
    {initial}
  {/if}
</span>
