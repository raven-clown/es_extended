<script>
  import Icon from "./Icon.svelte";

  let { items = [], value, onchange, small = false } = $props();

  let bar;
  let pill;
  let painted = false;

  function moveTo(animate) {
    if (!bar || !pill) return;
    const tab = bar.querySelector('.t-tab[aria-selected="true"]');
    const was = pill.style.opacity === "1";
    pill.style.opacity = tab ? "1" : "0";
    if (!tab) return;
    // After nothing was selected it fades in where it belongs
    const stay = !animate || !was;
    if (stay) pill.style.transition = animate ? "opacity var(--tabs-dur) var(--tabs-ease)" : "none";
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
    pill.style.width = `${tab.offsetWidth}px`;
    if (!stay) return;
    void pill.offsetWidth;
    pill.style.transition = "";
  }

  $effect(() => {
    void value;
    void items.length;
    moveTo(painted);
    painted = true;
  });

  $effect(() => {
    const sizes = new ResizeObserver(() => moveTo(false));
    sizes.observe(bar);
    document.fonts?.ready.then(() => moveTo(false));
    return () => sizes.disconnect();
  });
</script>

<div class="t-tabs r-tabs" class:small role="tablist" bind:this={bar}>
  <span class="t-tabs-pill" bind:this={pill}></span>
  {#each items as item (item.name)}
    <button type="button" class="t-tab" role="tab" aria-selected={value === item.name ? "true" : "false"} onclick={() => value !== item.name && onchange(item.name)}>
      {#if item.icon}<Icon name={item.icon} size={15} />{/if}<span>{item.label}</span>
    </button>
  {/each}
</div>

<style>
  .t-tabs {
    flex-shrink: 0;
  }
  .r-tabs .t-tab {
    flex: 1 1 auto;
    height: calc(33 * var(--u));
    justify-content: center;
    padding: 0 calc(14 * var(--u));
  }
  .t-tabs-pill {
    transition:
      transform var(--tabs-dur) var(--tabs-ease),
      width var(--tabs-dur) var(--tabs-ease),
      opacity var(--tabs-dur) var(--tabs-ease);
  }
  .t-tab :global(svg) {
    opacity: 0.75;
    transition: color var(--dur) var(--ease);
  }
  .t-tab[aria-selected="true"] :global(svg) {
    opacity: 1;
  }
  .r-tabs.small .t-tab {
    height: calc(26 * var(--u));
    padding: 0 calc(11 * var(--u));
    font-size: calc(12 * var(--u));
  }
  .r-tabs.small .t-tabs-pill {
    height: calc(26 * var(--u));
  }
</style>
