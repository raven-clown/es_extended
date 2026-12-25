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

<div class="t-tabs" class:small role="tablist" bind:this={bar}>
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
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .t-tab {
    flex: 1 1 auto;
    height: calc(34 * var(--u));
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    padding: 0 calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .t-tabs-pill {
    height: calc(34 * var(--u));
    transition:
      transform var(--tabs-dur) var(--tabs-ease),
      width var(--tabs-dur) var(--tabs-ease),
      opacity var(--tabs-dur) var(--tabs-ease);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 0 calc(14 * var(--u)) calc(-6 * var(--u)) rgba(var(--accent-rgb), 0.45);
  }
  .t-tab :global(svg) {
    opacity: 0.75;
    transition: color var(--dur) var(--ease);
  }
  .t-tab[aria-selected="true"] :global(svg) {
    opacity: 1;
    color: var(--accent);
  }
  .small .t-tab {
    height: calc(26 * var(--u));
    padding: 0 calc(11 * var(--u));
    font-size: calc(12 * var(--u));
  }
  .small .t-tabs-pill {
    height: calc(26 * var(--u));
  }
</style>
