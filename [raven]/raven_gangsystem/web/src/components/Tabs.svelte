<script>
  import { onMount, tick } from "svelte";

  // look: "nav" has a line below, "seg" and "plain" a pill behind the chosen one. One entry alone is not drawn
  let { items, value, onchange, look = "seg", wide = false } = $props();

  let bar = $state(null);
  let mark = $state(null);
  let settled = false;

  function move(animate) {
    const tab = bar?.querySelector('[aria-selected="true"]');
    if (!mark || !tab) return;
    if (!animate) mark.style.transition = "none";
    mark.style.transform = `translateX(${tab.offsetLeft}px)`;
    mark.style.width = `${tab.offsetWidth}px`;
    if (!animate) {
      void mark.offsetWidth;
      mark.style.transition = "";
    }
  }

  $effect(() => {
    value;
    items.map((i) => i.id + i.label).join();
    tick().then(() => {
      move(settled);
      settled = true;
    });
  });

  onMount(() => {
    const again = () => move(false);
    window.addEventListener("resize", again);
    document.fonts?.ready.then(again);
    return () => window.removeEventListener("resize", again);
  });
</script>

{#if items.length > 1}
  <div class="tabs {look}" class:wide role="tablist" bind:this={bar}>
    <span class="tabs-mark" bind:this={mark}></span>
    {#each items as item (item.id)}
      <button type="button" class="tab" role="tab" aria-selected={item.id === value ? "true" : "false"} onclick={() => item.id !== value && onchange(item.id)}>{item.label}</button>
    {/each}
  </div>
{/if}
