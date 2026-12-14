<script>
  import Icon from "./Icon.svelte";

  let { base = "", name, label = "", kind = "item", icon = "cash" } = $props();
  let step = $state(0);
  let loaded = $state(false);

  const sources = $derived(kind === "item" && base && name ? [`${base}/${name}.png`, `${base}/${name.toLowerCase()}.png`] : []);
  const src = $derived(sources[step]);
  const initials = $derived(
    String(label || name || "?")
      .replace(/[_-]+/g, " ")
      .trim()
      .split(/\s+/)
      .slice(0, 2)
      .map((w) => w[0])
      .join("")
      .toUpperCase()
  );

  $effect(() => {
    name;
    step = 0;
    loaded = false;
  });
</script>

<span class="img" class:account={kind !== "item"}>
  {#if kind !== "item"}
    <Icon name={icon} size={22} />
  {:else}
    <span class="mono" class:hide={loaded}>{initials}</span>
    {#if src}
      <img
        {src}
        alt=""
        draggable="false"
        class:show={loaded}
        onload={() => (loaded = true)}
        onerror={() => (step = sources[step + 1] && sources[step + 1] !== sources[step] ? step + 1 : 99)}
      />
    {/if}
  {/if}
</span>
