<script>
  import Icon from "./Icon.svelte";

  let { base, name, kind = "item", size = 22 } = $props();
  let step = $state(0);

  const sources = $derived(base && name ? [`${base}/${name}.png`, `${base}/${name.toLowerCase()}.png`] : []);
  const src = $derived(sources[step]);

  $effect(() => {
    name;
    step = 0;
  });
</script>

{#if src}
  <img {src} alt="" draggable="false" onerror={() => (step = step + (sources[step + 1] && sources[step + 1] !== sources[step] ? 1 : 9))} />
{:else}
  <span class="ph"><Icon name={kind === "weapon" ? "gun" : kind === "money" ? "cash" : "box"} {size} /></span>
{/if}
