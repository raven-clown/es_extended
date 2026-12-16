<script>
  import Icon from "./Icon.svelte";

  let { base, name, label = "", kind = "item", size = 22 } = $props();
  let step = $state(0);
  let loaded = $state(false);

  const sources = $derived(base && name ? [`${base}/${name}.png`, `${base}/${name.toLowerCase()}.png`] : []);
  const src = $derived(sources[step]);
  const letter = $derived((label || name || "?").replace(/^weapon_/i, "").trim().charAt(0).toUpperCase() || "?");

  $effect(() => {
    name;
    base;
    step = 0;
    loaded = false;
  });

  function failed() {
    loaded = false;
    step = step + (sources[step + 1] && sources[step + 1] !== sources[step] ? 1 : 9);
  }
</script>

<span class="pic" style="--ph: {size}">
  <span class="ph" class:hide={loaded}>
    {#if kind === "weapon"}<Icon name="gun" size={Math.round(size * 0.8)} />{:else if kind === "money"}<Icon name="cash" size={Math.round(size * 0.8)} />{:else if kind === "vehicle"}<Icon name="car" size={Math.round(size * 0.8)} />{:else}<span class="letter">{letter}</span>{/if}
  </span>
  {#if src}
    {#key src}
      <img {src} alt="" draggable="false" loading="lazy" decoding="async" class:ready={loaded} onload={() => (loaded = true)} onerror={failed} />
    {/key}
  {/if}
</span>
